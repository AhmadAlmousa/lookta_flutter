import { findProviderValue } from "../_shared/aliexpress_gateway.ts";

/// Reads up to [maximum] HTTPS image URLs from the provider's image list.
export function boundedStrings(value: unknown, maximum: number): string[] {
  // Image lists arrive as `{ "string": [...] }` on the affiliate endpoints.
  const unwrapped = value && typeof value === "object" && !Array.isArray(value)
    ? (value as Record<string, unknown>)["string"]
    : value;
  const values = Array.isArray(unwrapped)
    ? unwrapped
    : typeof unwrapped === "string"
    ? unwrapped.split(/[;,]/)
    : [];
  return values
    .filter((item): item is string => typeof item === "string")
    .map((item) => item.trim())
    .filter((item) => item.startsWith("https://"))
    .slice(0, maximum);
}

/// A non-empty trimmed string, or nothing.
///
/// `findProviderValue` answers whatever the provider put there, and an empty
/// string is one of the things it puts there. Without this an affiliate reply
/// carrying `""` would satisfy a `??` and shadow the Dropshipping title that
/// was actually available.
export function stringOrNull(value: unknown): string | null {
  if (typeof value === "number" && Number.isFinite(value)) return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// A finite number, or nothing. Provider prices arrive as strings.
export function numberOrNull(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) && parsed >= 0 ? parsed : null;
}

/// An ISO 4217 code, or nothing.
///
/// The snapshot column refuses anything else, and a bad code must not fail an
/// otherwise good import.
export function currencyOrNull(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const code = value.trim().toUpperCase();
  return /^[A-Z]{3}$/.test(code) ? code : null;
}

/// The provider's own category for this product, most specific first.
///
/// The affiliate reply names the category twice, at two levels. The second
/// level is what a curator would recognise as the category, so it wins; the
/// first level is the fallback for a product the provider only classified
/// coarsely.
export function sourceCategoryFrom(
  result: unknown,
): { id: string; name: string } | null {
  for (const level of ["second_level", "first_level"]) {
    const id = findProviderValue(result, [`${level}_category_id`]);
    const name = findProviderValue(result, [`${level}_category_name`]);
    if (
      (typeof id === "string" && id.trim() !== "") || typeof id === "number"
    ) {
      return {
        id: String(id).trim(),
        name: typeof name === "string" && name.trim() !== ""
          ? name.trim()
          : String(id).trim(),
      };
    }
  }
  return null;
}
