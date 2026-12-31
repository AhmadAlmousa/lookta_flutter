import orders from "../_shared/fixtures/affiliate_orders.json" with {
  type: "json",
};
import { normalizeOrder } from "./order.ts";
import { readWindow, windowStart } from "./window.ts";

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

// The feed states no unit for its whole-number amounts, so none is guessed.
Deno.test("money is kept in the source record and claimed nowhere else", () => {
  const order = normalizeOrder(wellFormedOrder);
  assertEqual(order?.sourcePayload["paid_amount"], "1000", "as received");
  assertEqual(
    Object.values(order ?? {}).some((value) =>
      [1000, 980, 35, 30].includes(value as number)
    ),
    false,
    "no normalized amount",
  );
});

Deno.test("a record with neither order id is skipped, not guessed", () => {
  const order = normalizeOrder({ order_status: "Payment Completed" });
  assertEqual(order, null, "no identifiable order");
});

function page(count: number, from = 0, next = `after-${from + count}`) {
  return {
    resp_result: {
      resp_code: 200,
      result: {
        current_record_count: count,
        max_query_index_id: next,
        orders: Array.from({ length: count }, (_, index) => ({
          order_id: 1,
          sub_order_id: from + index,
        })),
      },
    },
  };
}

async function failureOf(run: Promise<unknown>): Promise<string> {
  try {
    await run;
  } catch (error) {
    return (error as Error).message;
  }
  throw new Error("expected a failure");
}

Deno.test("orders are read in both list shapes, and none is not an error", async () => {
  for (const reply of [orders.simplified, orders.wrapped]) {
    const read = await readWindow(() => Promise.resolve(reply));
    assertEqual(read.length, 1, "one order");
    const order = normalizeOrder(read[0] as Record<string, unknown>);
    assertEqual(order?.externalOrderId, "222222", "identifier");
    assertEqual(order?.aliProductId, "22222223333", "numeric product id");
  }
  for (const reply of [orders.emptySimplified, orders.emptyWrapped]) {
    assertEqual(await readWindow(() => Promise.resolve(reply)), [], "none");
  }
});

Deno.test("a full page leads to the next one", async () => {
  const asked: (string | undefined)[] = [];
  const read = await readWindow((startIndex) => {
    asked.push(startIndex);
    // The next page starts at the index it was given, so one order repeats.
    return Promise.resolve(startIndex === undefined ? page(50) : page(20, 49));
  });
  assertEqual(asked, [undefined, "after-50"], "indexes");
  assertEqual(read.length, 69, "the repeated order counts once");
});

Deno.test("a window that cannot be read whole fails instead of shrinking", async () => {
  const unreadable = {
    resp_result: {
      resp_code: 200,
      result: { current_record_count: 3, orders: "renamed" },
    },
  };
  assertEqual(
    await failureOf(readWindow(() => Promise.resolve(unreadable))),
    "AliExpress reported 3 orders and 0 were readable.",
    "unreadable",
  );
  assertEqual(
    await failureOf(readWindow(() => Promise.resolve(page(50)))),
    "AliExpress returned the same page of orders twice.",
    "stuck",
  );
  let served = 0;
  assertEqual(
    await failureOf(readWindow(() => {
      served += 50;
      return Promise.resolve(page(50, served));
    })),
    "More than 250 orders in one window.",
    "too many",
  );
});

Deno.test("a window reaches back past a long gap between runs", () => {
  const now = new Date("2027-03-01T00:00:00Z");
  const start = (last: string | null) =>
    windowStart(now, last === null ? null : new Date(last)).toISOString()
      .slice(0, 10);
  assertEqual(start(null), "2027-01-30", "first run");
  assertEqual(start("2027-02-28T00:00:00Z"), "2027-01-30", "run yesterday");
  assertEqual(start("2027-01-10T00:00:00Z"), "2027-01-09", "seven weeks ago");
});
