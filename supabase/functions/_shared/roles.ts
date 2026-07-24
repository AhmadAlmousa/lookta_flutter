import { HttpError } from "./http.ts";
import type { SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "./database.types.ts";

type Role = "shopper" | "curator" | "administrator";

export function userIdFromClaims(claims: unknown): string {
  if (!claims || typeof claims !== "object") {
    throw new HttpError(401, "unauthenticated", "Authentication is required.");
  }
  const record = claims as Record<string, unknown>;
  const value = record.sub ?? record.id;
  if (typeof value !== "string" || value.length === 0) {
    throw new HttpError(401, "unauthenticated", "Authentication is required.");
  }
  return value;
}

export async function requireRole(
  client: SupabaseClient<Database>,
  userId: string,
  allowedRoles: readonly Role[],
): Promise<Role> {
  const { data, error } = await client
    .from("profiles")
    .select("role,is_active")
    .eq("id", userId)
    .single();

  const profile = data as { role?: Role; is_active?: boolean } | null;
  if (error || !profile?.is_active || !profile.role) {
    throw new HttpError(
      403,
      "inactive_profile",
      "An active profile is required.",
    );
  }
  if (!allowedRoles.includes(profile.role)) {
    throw new HttpError(
      403,
      "forbidden",
      "This role cannot perform the action.",
    );
  }
  return profile.role;
}
