import { HttpError } from "./http.ts";

const uuidPattern =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function requiredString(
  input: Record<string, unknown>,
  key: string,
  maximumLength: number,
): string {
  const value = input[key];
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new HttpError(400, "invalid_input", `${key} is required.`);
  }
  const normalized = value.trim();
  if (normalized.length > maximumLength) {
    throw new HttpError(400, "invalid_input", `${key} is too long.`);
  }
  return normalized;
}

export function optionalString(
  input: Record<string, unknown>,
  key: string,
  maximumLength: number,
): string | undefined {
  const value = input[key];
  if (value === undefined || value === null || value === "") return undefined;
  if (typeof value !== "string" || value.length > maximumLength) {
    throw new HttpError(400, "invalid_input", `${key} is invalid.`);
  }
  return value.trim();
}

export function requiredUuid(
  input: Record<string, unknown>,
  key: string,
): string {
  const value = requiredString(input, key, 36);
  if (!uuidPattern.test(value)) {
    throw new HttpError(400, "invalid_input", `${key} must be a UUID.`);
  }
  return value;
}

export function optionalUuid(
  input: Record<string, unknown>,
  key: string,
): string | undefined {
  const value = optionalString(input, key, 36);
  if (value !== undefined && !uuidPattern.test(value)) {
    throw new HttpError(400, "invalid_input", `${key} must be a UUID.`);
  }
  return value;
}

export function countryCode(
  input: Record<string, unknown>,
  key = "country_code",
): string {
  const value = requiredString(input, key, 2).toUpperCase();
  if (!/^[A-Z]{2}$/.test(value)) {
    throw new HttpError(
      400,
      "invalid_input",
      `${key} must be ISO 3166-1 alpha-2.`,
    );
  }
  return value;
}

export function currencyCode(
  input: Record<string, unknown>,
  key = "currency_code",
): string {
  const value = requiredString(input, key, 3).toUpperCase();
  if (!/^[A-Z]{3}$/.test(value)) {
    throw new HttpError(400, "invalid_input", `${key} must be ISO 4217.`);
  }
  return value;
}

export function objectValue(
  input: Record<string, unknown>,
  key: string,
): Record<string, unknown> {
  const value = input[key];
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new HttpError(400, "invalid_input", `${key} must be an object.`);
  }
  return value as Record<string, unknown>;
}

export function arrayValue(
  input: Record<string, unknown>,
  key: string,
  maximumLength: number,
): unknown[] {
  const value = input[key];
  if (!Array.isArray(value) || value.length > maximumLength) {
    throw new HttpError(
      400,
      "invalid_input",
      `${key} must be an array with at most ${maximumLength} items.`,
    );
  }
  return value;
}
