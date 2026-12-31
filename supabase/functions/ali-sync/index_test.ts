import affiliate from "../_shared/fixtures/affiliate_product.json" with {
  type: "json",
};
import {
  availabilityFor,
  comparablePrice,
  diffFor,
  materialAlerts,
  normalizeLiveSnapshot,
  productRecordsById,
} from "./snapshot.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

Deno.test("diffFor reports nothing when the frozen columns still agree", () => {
  const frozen = {
    price_amount: 18.2,
    positive_feedback_percent: 96.4,
    orders_30d: 240,
  };
  assertEqual(diffFor(frozen, { ...frozen }), null, "unchanged");
});

Deno.test("diffFor reports only the columns that moved", () => {
  const diff = diffFor(
    { price_amount: 18.2, positive_feedback_percent: 96.4, orders_30d: 240 },
    { price_amount: 21.5, positive_feedback_percent: 96.4, orders_30d: 300 },
  );
  assertEqual(
    diff,
    {
      price_amount: { from: 18.2, to: 21.5 },
      orders_30d: { from: 240, to: 300 },
    },
    "diff",
  );
});

Deno.test("normalizeLiveSnapshot reads the target-currency price first", () => {
  const snapshot = normalizeLiveSnapshot({
    product_id: 1005010011746112,
    target_sale_price: "21.50",
    target_sale_price_currency: "USD",
    sale_price: "80.00",
    sale_price_currency: "AED",
    evaluate_rate: "96.4%",
    lastest_volume: "300",
  });
  assertEqual(
    snapshot,
    {
      price_amount: 21.5,
      price_currency: "USD",
      positive_feedback_percent: 96.4,
      orders_30d: 300,
      is_available: true,
    },
    "snapshot",
  );
});

Deno.test("normalizeLiveSnapshot treats a missing record as unavailable", () => {
  assertEqual(
    normalizeLiveSnapshot(undefined),
    {
      price_amount: null,
      price_currency: null,
      positive_feedback_percent: null,
      orders_30d: null,
      is_available: false,
    },
    "absent",
  );
});

Deno.test("availabilityFor: an affiliate refusal always wins", () => {
  assertEqual(availabilityFor(false, true), "unavailable", "refused+soldHere");
  assertEqual(availabilityFor(false, false), "unavailable", "refused+not");
});

Deno.test("availabilityFor: a country refusal only narrows a live product (D5)", () => {
  assertEqual(availabilityFor(true, true), "available", "sold everywhere");
  assertEqual(
    availabilityFor(true, false),
    "no_longer_ships_to_market",
    "country refusal",
  );
});

Deno.test("materialAlerts: a price move under 5% is not material", () => {
  const alerts = materialAlerts({
    diff: { price_amount: { from: 100, to: 104 } },
    previousAvailability: "available",
    currentAvailability: "available",
  });
  assertEqual(alerts, [], "no alert");
});

Deno.test("materialAlerts: a price move at or past 5% raises one alert", () => {
  const alerts = materialAlerts({
    diff: { price_amount: { from: 100, to: 106 } },
    previousAvailability: "available",
    currentAvailability: "available",
  });
  assertEqual(
    alerts,
    [{
      alert_type: "price",
      before_value: { price_amount: 100 },
      after_value: { price_amount: 106, change_percent: 6 },
    }],
    "price alert",
  );
});

Deno.test("materialAlerts: a fresh delisting raises an availability alert", () => {
  const alerts = materialAlerts({
    diff: null,
    previousAvailability: "available",
    currentAvailability: "unavailable",
  });
  assertEqual(
    alerts,
    [{
      alert_type: "availability",
      before_value: { availability: "available" },
      after_value: {
        availability: "unavailable",
        reason: "delisted_or_out_of_stock",
      },
    }],
    "delisted",
  );
});

Deno.test("materialAlerts: D5's country refusal alerts with its own reason", () => {
  const alerts = materialAlerts({
    diff: null,
    previousAvailability: "available",
    currentAvailability: "no_longer_ships_to_market",
  });
  assertEqual(
    alerts,
    [{
      alert_type: "availability",
      before_value: { availability: "available" },
      after_value: {
        availability: "no_longer_ships_to_market",
        reason: "no_longer_ships_to_market",
      },
    }],
    "country refusal alert",
  );
});

Deno.test("materialAlerts: staying unavailable does not re-alert every run", () => {
  const alerts = materialAlerts({
    diff: null,
    previousAvailability: "unavailable",
    currentAvailability: "unavailable",
  });
  assertEqual(alerts, [], "no repeat alert");
});

Deno.test("materialAlerts: recovering availability raises nothing", () => {
  const alerts = materialAlerts({
    diff: null,
    previousAvailability: "unavailable",
    currentAvailability: "available",
  });
  assertEqual(alerts, [], "silent recovery");
});

Deno.test("a live product is found by its numeric identifier", () => {
  for (const reply of [affiliate.simplified, affiliate.wrapped]) {
    const live = normalizeLiveSnapshot(
      productRecordsById(reply).get("1005009870146739"),
    );
    assertEqual(live.is_available, true, "available");
    assertEqual(live.price_amount, 46.17, "price");
  }
  for (const reply of [affiliate.emptySimplified, affiliate.emptyWrapped]) {
    assertEqual(productRecordsById(reply).size, 0, "genuinely absent");
  }
});

Deno.test("records that cannot be read fail the batch, not the products", () => {
  let raised = false;
  try {
    productRecordsById({
      resp_result: {
        resp_code: 200,
        result: { current_record_count: 2, products: [{ id: 1 }, { id: 2 }] },
      },
    });
  } catch {
    raised = true;
  }
  assertEqual(raised, true, "unreadable");
});

Deno.test("a field with no value on either side has not drifted", () => {
  const accepted = {
    price_amount: null,
    positive_feedback_percent: null,
    orders_30d: 240,
  };
  const live = {
    price_amount: 46.17,
    positive_feedback_percent: 96.3,
    orders_30d: null,
  };
  assertEqual(diffFor(accepted, live), null, "nothing to compare");
});

Deno.test("a price is compared only within its own currency", () => {
  const live = normalizeLiveSnapshot({
    target_sale_price: "46.17",
    target_sale_price_currency: "USD",
  });
  assertEqual(
    comparablePrice({ price_amount: 54.99, price_currency: "USD" }, live),
    54.99,
    "same currency",
  );
  assertEqual(
    comparablePrice({ price_amount: 206.21, price_currency: "SAR" }, live),
    null,
    "another currency",
  );
  assertEqual(comparablePrice(null, live), null, "never accepted");
});
