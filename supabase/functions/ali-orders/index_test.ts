import { normalizeOrder } from "./index.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

const wellFormedOrder = {
  order_id: "3333333",
  sub_order_id: "222222",
  order_status: "Completed Settlement",
  product_id: "22222223333",
  product_count: "2",
  ship_to_country: "SA",
  settled_currency: "USD",
  paid_amount: "1000",
  finished_amount: "980",
  estimated_paid_commission: "35",
  estimated_finished_commission: "30",
  paid_time: "2019-08-15 00:00:00",
  completed_settlement_time: "2019-08-20 00:00:00",
};

Deno.test("a well-formed order maps every field", () => {
  const order = normalizeOrder(wellFormedOrder);
  assertEqual(order?.externalOrderId, "222222", "external order id");
  assertEqual(order?.normalizedStatus, "settled", "normalized status");
  assertEqual(order?.sourceStatus, "Completed Settlement", "source status");
  assertEqual(order?.aliProductId, "22222223333", "product id");
  assertEqual(order?.countryCode, "SA", "country");
  assertEqual(order?.units, 2, "units");
  // Settled orders read the finished amount, the more settled figure.
  assertEqual(order?.grossAmount, 980, "gross amount");
  assertEqual(order?.estimatedCommission, 35, "estimated commission");
  // Only recorded once the status is actually "settled".
  assertEqual(order?.settledCommission, 30, "settled commission");
  assertEqual(order?.orderedAt, "2019-08-15T00:00:00-08:00", "ordered at");
  assertEqual(order?.settledAt, "2019-08-20T00:00:00-08:00", "settled at");
});

Deno.test("missing optional numeric fields fall back safely", () => {
  const order = normalizeOrder({
    order_id: "1",
    sub_order_id: "2",
    order_status: "Payment Completed",
  });
  assertEqual(order?.units, 1, "default units");
  assertEqual(order?.grossAmount, null, "no amount known");
  assertEqual(order?.estimatedCommission, null, "no commission known");
  // Not settled, so no settled commission even if one were present.
  assertEqual(order?.settledCommission, null, "unsettled has no commission");
  assertEqual(order?.orderedAt, null, "no paid time");
});

Deno.test("an unrecognized order_status is stored, not thrown", () => {
  const order = normalizeOrder({
    order_id: "1",
    sub_order_id: "2",
    order_status: "Something New AliExpress Invented",
  });
  assertEqual(order?.normalizedStatus, "unknown", "safe fallback status");
  assertEqual(
    order?.sourceStatus,
    "Something New AliExpress Invented",
    "raw status preserved",
  );
});

Deno.test("amount strings with stray characters still parse", () => {
  const order = normalizeOrder({
    order_id: "1",
    sub_order_id: "2",
    order_status: "Payment Completed",
    paid_amount: "$1,000.50 USD",
    estimated_paid_commission: "≈ 35.25",
  });
  assertEqual(order?.grossAmount, 1000.5, "cleaned paid amount");
  assertEqual(order?.estimatedCommission, 35.25, "cleaned commission");
});

Deno.test("a record with neither order id is skipped, not guessed", () => {
  const order = normalizeOrder({ order_status: "Payment Completed" });
  assertEqual(order, null, "no identifiable order");
});
