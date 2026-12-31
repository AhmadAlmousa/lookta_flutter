import { shopperCountry, shopperCurrency } from "./validation.ts";

function refused(read: () => string): boolean {
  try {
    read();
    return false;
  } catch {
    return true;
  }
}

Deno.test("a public call may name only a market Lookta offers", () => {
  if (shopperCountry({ country_code: "sa" }) !== "SA") {
    throw new Error("a supported country is accepted in either case");
  }
  if (shopperCurrency({ currency_code: "SAR" }) !== "SAR") {
    throw new Error("a supported currency is accepted");
  }
  if (!refused(() => shopperCountry({ country_code: "FR" }))) {
    throw new Error("an unsupported country is refused");
  }
  // Kuwait is a destination, but the dinar has no rate to convert with.
  if (!refused(() => shopperCurrency({ currency_code: "KWD" }))) {
    throw new Error("an unsupported currency is refused");
  }
});
