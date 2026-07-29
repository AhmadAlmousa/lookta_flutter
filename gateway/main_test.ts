import { assertEquals, assertThrows } from "@std/assert";

import { kindOf, outputShapes } from "./main.ts";
import { applyStrings, collectStrings } from "./azure.ts";
import { assertPublicHttpsUrl } from "./routing.ts";

Deno.test("each caller is recognised by the shape of its own body", () => {
  assertEquals(
    kindOf({ instruction: "brighten", image: { base64: "x" } }),
    "image",
  );
  assertEquals(
    kindOf({ action: "translate_product", target_language: "en" }),
    "translation",
  );
  assertEquals(kindOf({ action: "draft_product", input: {} }), "text");
});

Deno.test("a translated reply keeps the shape it arrived in", () => {
  const content = {
    title: "مصباح",
    pros: ["خفيف", "أنيق"],
    nested: { note: "جيد", count: 3 },
  };

  const texts = collectStrings(content);
  assertEquals(texts, ["مصباح", "خفيف", "أنيق", "جيد"]);

  const rebuilt = applyStrings(content, ["lamp", "light", "elegant", "good"]);
  assertEquals(rebuilt, {
    title: "lamp",
    pros: ["light", "elegant"],
    nested: { note: "good", count: 3 },
  });
});

Deno.test("a short reply leaves the untranslated strings alone", () => {
  // Azure returning fewer items than were sent must not blank the remainder.
  assertEquals(applyStrings({ a: "one", b: "two" }, ["واحد"]), {
    a: "واحد",
    b: "two",
  });
});

Deno.test("every text action the caller may send has an answer shape", () => {
  // `ai-assist` gates these names itself; a name it accepts but this map has
  // never heard of would reach a model with no shape instruction at all, and
  // the Dart side would then parse whatever came back.
  for (
    const action of [
      "draft_product",
      "improve_field",
      "generate_pros_cons",
      "generate_use_cases",
      "suggest_template",
      "assist_review",
      "explain_opportunity",
    ]
  ) {
    assertEquals(typeof outputShapes[action], "string", action);
  }
});

Deno.test("the gateway refuses an endpoint inside its own network", () => {
  for (
    const hostile of [
      "https://localhost/v1",
      "https://127.0.0.1/v1",
      "https://192.168.1.1/v1",
      "https://10.0.0.5/v1",
      "https://172.16.0.9/v1",
      "https://169.254.169.254/latest/meta-data",
      "http://api.openai.com/v1",
      "https://user:pass@api.openai.com/v1",
    ]
  ) {
    assertThrows(() => assertPublicHttpsUrl(hostile), Error, "", hostile);
  }

  assertEquals(
    assertPublicHttpsUrl("https://api.openai.com/v1").hostname,
    "api.openai.com",
  );
});
