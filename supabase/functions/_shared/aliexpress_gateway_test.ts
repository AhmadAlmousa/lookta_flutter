import orders from "./fixtures/affiliate_orders.json" with { type: "json" };
import affiliate from "./fixtures/affiliate_product.json" with { type: "json" };
import freight from "./fixtures/ds_freight.json" with { type: "json" };
import dsProduct from "./fixtures/ds_product.json" with { type: "json" };
import {
  approvedGateway,
  callBusiness,
  findProviderValue,
  listFrom,
  parseReply,
  ProviderRefusal,
  refusalFrom,
  signatureBase,
  signed,
} from "./aliexpress_gateway.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

// The difference between the two interface families is the whole reason the
// signer takes a path, so it is what gets tested.
Deno.test("a business call sorts its parameters and prefixes nothing", () => {
  assertEqual(
    signatureBase({
      method: "aliexpress.ds.product.get",
      app_key: "123",
      product_id: "999",
      sign: "ignored",
    }),
    "app_key123methodaliexpress.ds.product.getproduct_id999",
    "business base",
  );
});

Deno.test("a system call prepends its API path", () => {
  assertEqual(
    signatureBase(
      { app_key: "123", refresh_token: "abc" },
      "/auth/token/refresh",
    ),
    "/auth/token/refreshapp_key123refresh_tokenabc",
    "base",
  );
});

Deno.test("blank values are left out of the signature", () => {
  assertEqual(
    signatureBase({ app_key: "1", target_language: "", keywords: "  " }),
    "app_key1",
    "base",
  );
});

// The expected value was computed outside this code, in Python, by following
// `IopUtils.signApiRequest`. `queryDeliveryReq` is here because its capital
// letters are where a language-aware sort and the SDK's part ways.
Deno.test("a signature matches the SDK's algorithm", async () => {
  const { sign } = await signed({
    app_key: "123",
    method: "aliexpress.ds.product.get",
    product_id: "999",
    simplify: "true",
    queryDeliveryReq: "x",
    blank: "  ",
  }, "secret");
  assertEqual(
    sign,
    "E5D1A5A89694D40DDF595BA56D22B2C766FC4C2026ED21BEDE1486F370D8B427",
    "signature",
  );
});

Deno.test("only AliExpress's own hosts can be configured", () => {
  approvedGateway("https://api-sg.aliexpress.com/sync");
  for (
    const refused of [
      "http://api-sg.aliexpress.com/sync",
      "https://api-sg.aliexpress.com.example.com/sync",
      "https://user@api-sg.aliexpress.com/sync",
    ]
  ) {
    let raised = false;
    try {
      approvedGateway(refused);
    } catch {
      raised = true;
    }
    assertEqual(raised, true, refused);
  }
});

Deno.test("an identifier past 2^53 keeps every digit", () => {
  const reply = parseReply(
    '{"order_id":9123456789012345678,"product_id":1005009870146739,"p":1.5}',
  );
  assertEqual(
    reply,
    { order_id: "9123456789012345678", product_id: 1005009870146739, p: 1.5 },
    "reply",
  );
});

Deno.test("a list reads the same in both shapes", () => {
  for (
    const [name, pair, key] of [
      ["products", affiliate, "products"],
      ["orders", orders, "orders"],
      ["options", dsProduct, "ae_item_sku_info_dtos"],
      ["freight", freight, "delivery_options"],
    ] as const
  ) {
    const simplified = listFrom(findProviderValue(pair.simplified, [key]));
    const wrapped = listFrom(findProviderValue(pair.wrapped, [key]));
    assertEqual(simplified.length > 0, true, `${name} are present`);
    assertEqual(wrapped.length, simplified.length, `${name} in both`);
  }
  assertEqual(listFrom({}), [], "an empty wrapper is an empty list");
  assertEqual(listFrom(undefined), [], "an absent list is an empty list");
});

Deno.test("an answer is not a refusal, even an empty one", () => {
  for (
    const [name, reply] of Object.entries({
      product: affiliate.simplified,
      wrappedProduct: affiliate.wrapped,
      unknownProduct: affiliate.emptySimplified,
      wrappedUnknownProduct: affiliate.emptyWrapped,
      orders: orders.simplified,
      noOrders: orders.emptySimplified,
      wrappedNoOrders: orders.emptyWrapped,
      dsProduct: dsProduct.simplified,
      wrappedDsProduct: dsProduct.wrapped,
      freight: freight.simplified,
      wrappedFreight: freight.wrapped,
    })
  ) {
    assertEqual(refusalFrom(reply), null, name);
  }
});

Deno.test("a refusal is recognised wherever the reply puts it", () => {
  for (
    const [reply, kind, code] of [
      [affiliate.throttled, "throttled", "ApiCallLimit"],
      [freight.limited, "throttled", "508"],
      [affiliate.unknownMethod, "other", "InvalidApiPath"],
      // A malformed request answers with nothing at all, which read as a
      // product that had been taken down.
      [affiliate.malformedSimplified, "other", "no_resp_code"],
      [affiliate.malformedWrapped, "other", "no_resp_code"],
      [dsProduct.notSoldHere, "not_sold_here", "602"],
      [dsProduct.notFound, "not_found", "605"],
      [dsProduct.systemError, "other", "404"],
      [freight.undeliverable, "not_sold_here", "505"],
      [freight.undeliverableWrapped, "not_sold_here", "505"],
      [
        { error_response: { code: "InsufficientPermission", msg: "denied" } },
        "permission",
        "InsufficientPermission",
      ],
      [
        { error_response: { code: "IllegalAccessToken", msg: "expired" } },
        "token",
        "IllegalAccessToken",
      ],
      [{ code: "ServiceTimeout", message: "slow" }, "other", "ServiceTimeout"],
    ] as const
  ) {
    const refusal = refusalFrom(reply as Record<string, unknown>);
    assertEqual(refusal?.kind, kind, `${code} kind`);
    assertEqual(refusal?.providerCode, code, `${code} code`);
  }
});

/// Answers each request with the next reply, and records what was sent.
async function withReplies<T>(
  replies: unknown[],
  run: (sent: URLSearchParams[]) => Promise<T>,
): Promise<T> {
  const original = globalThis.fetch;
  const sent: URLSearchParams[] = [];
  globalThis.fetch = (_input, init) => {
    sent.push(init?.body as URLSearchParams);
    return Promise.resolve(Response.json(replies[sent.length - 1]));
  };
  try {
    return await run(sent);
  } finally {
    globalThis.fetch = original;
  }
}

const call = {
  endpoint: "https://api-sg.aliexpress.com/sync",
  appKey: "123",
  appSecret: "secret",
  method: "aliexpress.affiliate.productdetail.get",
  parameters: { product_ids: "1" },
};

Deno.test("every call asks for the documented reply shape", async () => {
  await withReplies([affiliate.simplified], async (sent) => {
    await callBusiness({ ...call, accessToken: "token" });
    assertEqual(sent[0].get("simplify"), "true", "simplify");
    assertEqual(sent[0].get("format"), "json", "format");
    assertEqual(sent[0].get("v"), "2.0", "version");
    assertEqual(sent[0].get("access_token"), "token", "grant");
  });
});

Deno.test("a throttled call waits past the ban and asks once more", async () => {
  await withReplies(
    [affiliate.throttled, affiliate.simplified],
    async (sent) => {
      const waits: number[] = [];
      const reply = await callBusiness(call, (milliseconds) => {
        waits.push(milliseconds);
        return Promise.resolve();
      });
      assertEqual(sent.length, 2, "requests");
      assertEqual(waits[0] >= 1000 && waits[0] <= 2000, true, "wait");
      assertEqual(refusalFrom(reply), null, "answered");
    },
  );
});

Deno.test("nothing else is retried, and throttling only once", async () => {
  for (
    const [replies, requests] of [
      [[affiliate.unknownMethod], 1],
      [[dsProduct.notSoldHere], 1],
      [[affiliate.throttled, affiliate.throttled], 2],
    ] as const
  ) {
    await withReplies([...replies], async (sent) => {
      let raised: unknown;
      try {
        await callBusiness(call, () => Promise.resolve());
      } catch (error) {
        raised = error;
      }
      assertEqual(raised instanceof ProviderRefusal, true, "refused");
      assertEqual(sent.length, requests, "requests");
    });
  }
});
