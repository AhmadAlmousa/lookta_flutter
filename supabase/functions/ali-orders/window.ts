import { findProviderValue, listFrom } from "../_shared/aliexpress_gateway.ts";

/// The provider's own cap on one page of orders.
export const pageSize = 50;

/// How many pages one stream may read per run. Four streams share a single
/// Edge Function invocation, which has an execution limit.
const maximumPages = 5;

const dayMs = 24 * 60 * 60 * 1_000;

/// Where a run starts reading, given when the last complete one began.
///
/// Thirty days back, so a status that moved late is seen again, or further if
/// nobody has run the job for longer than that. The extra day covers orders
/// AliExpress lists some time after the fact.
export function windowStart(now: Date, lastComplete: Date | null): Date {
  const usual = now.getTime() - 30 * dayMs;
  const sinceLast = lastComplete === null
    ? usual
    : lastComplete.getTime() - dayMs;
  return new Date(Math.min(usual, sinceLast));
}

function keyOf(order: unknown): string {
  const record = order as Record<string, unknown> | null;
  return `${record?.["order_id"]}/${record?.["sub_order_id"]}`;
}

/// Reads every order in one window, or throws rather than return some of them.
///
/// `fetchPage` answers one page, starting at a query index when given one. The
/// documentation names that index without saying which way the feed is sorted,
/// so nothing is resumed from it between runs: every run reads its whole
/// window again, which costs a few calls and cannot skip an order. Within a
/// run, a page that brings nothing new means the index led nowhere, and that
/// is an error to look at, not the end of the feed.
export async function readWindow(
  fetchPage: (startIndex?: string) => Promise<Record<string, unknown>>,
): Promise<unknown[]> {
  const orders = new Map<string, unknown>();
  let startIndex: string | undefined;

  for (let page = 0; page < maximumPages; page += 1) {
    const reply = await fetchPage(startIndex);
    const list = listFrom(findProviderValue(reply, ["orders"]));
    const stated = Number(
      findProviderValue(reply, ["current_record_count"]) ?? 0,
    );
    if (stated > list.length) {
      throw new Error(
        `AliExpress reported ${stated} orders and ${list.length} were readable.`,
      );
    }

    const known = orders.size;
    for (const order of list) orders.set(keyOf(order), order);
    if (list.length < pageSize) return [...orders.values()];
    if (orders.size === known) {
      throw new Error("AliExpress returned the same page of orders twice.");
    }

    const next = findProviderValue(reply, ["max_query_index_id"]);
    if (typeof next !== "string" || next === "") {
      throw new Error("A full page of orders did not say where the next is.");
    }
    startIndex = next;
  }
  throw new Error(
    `More than ${maximumPages * pageSize} orders in one window.`,
  );
}
