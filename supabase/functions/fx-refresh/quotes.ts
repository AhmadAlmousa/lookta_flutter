/// Units of each currency per 1 USD, fixed by the issuing central bank.
///
/// These are hard pegs, not estimates: SAR has been 3.75/USD since 1986 (SAMA),
/// AED 3.6725 since 1997 (CBUAE), QAR 3.64 (QCB), OMR 0.384497 (CBO) and BHD
/// 0.376 (CBB). Deriving them from a USD base is therefore exact.
///
/// KWD is deliberately absent. Kuwait pegs the dinar to an undisclosed
/// currency basket rather than to the dollar, so its rate drifts daily and
/// cannot be represented as a constant here.
/// ponytail: add KWD only alongside a basket-rate feed, never as a constant.
export const usdPegs: Record<string, number> = {
  SAR: 3.75,
  AED: 3.6725,
  QAR: 3.64,
  OMR: 0.384497,
  BHD: 0.376,
};

const baseCurrency = "SAR";
/// One published exchange rate and its source.
export interface Quote {
  currency: string;
  rate: number;
  source: string;
}

/// Converts USD-denominated rates into quotes against [base].
///
/// Every rate answers "how many of this currency is one base unit worth", so
/// `usdPerQuote / usdPerBase` is the whole conversion. Pegged currencies are
/// always included; reference rates are merged in only when they were fetched.
///
/// The base is a parameter because products carry the price currency the
/// provider quoted — usually USD, since AliExpress cannot quote SAR — while
/// shoppers read prices in their own display currency. Publishing only
/// SAR-based rows would leave every USD-priced product unconverted.
export function quotesFromUsd(
  referenceRates: Record<string, number>,
  base: string = baseCurrency,
): Quote[] {
  const usdPer: Record<string, number> = {
    USD: 1,
    ...usdPegs,
    ...referenceRates,
  };
  const usdPerBase = usdPer[base];
  if (!usdPerBase) return [];

  const floating = (currency: string) => currency in referenceRates;
  return Object.entries(usdPer)
    .filter(([currency]) => currency !== base)
    .map(([currency, usdPerQuote]) => ({
      currency,
      rate: usdPerQuote / usdPerBase,
      source: floating(currency) || floating(base)
        ? "frankfurter.dev"
        : "central_bank_peg",
    }));
}
