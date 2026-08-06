import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  requirePost,
} from "../_shared/http.ts";
import { userIdFromClaims } from "../_shared/roles.ts";

/// Closes the caller's own account, and only ever the caller's own.
///
/// There is no `user_id` in the body on purpose. An administrator removing
/// somebody else is a different action with a different audit trail, and it
/// already exists on `admin-users`; accepting an identifier here would make
/// this a second, weaker path to it.
export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const userId = userIdFromClaims(context.userClaims);

      const { data: profile, error: profileError } = await context.supabaseAdmin
        .from("profiles")
        .select("id,role,display_name")
        .eq("id", userId)
        .maybeSingle();
      if (profileError) throw profileError;
      if (!profile) {
        throw new HttpError(404, "no_profile", "This account has no profile.");
      }

      // Written out rather than looped, because each of these is `on delete
      // restrict` against `public.profiles` for its own reason and the column
      // names differ. That restriction is deliberate: a curator's products are
      // the catalogue, and deleting the person must not withdraw them as a
      // side effect.
      //
      // So the account's *contents* decide the outcome, not the label on its
      // role. Somebody who curated last year and is a shopper today still
      // holds products, and a delete that succeeded for them would be the same
      // catastrophe under a different name.
      const counts = await Promise.all([
        context.supabaseAdmin.from("products")
          .select("*", { count: "exact", head: true }).eq("owner_id", userId),
        context.supabaseAdmin.from("product_campaigns")
          .select("*", { count: "exact", head: true }).eq("owner_id", userId),
        context.supabaseAdmin.from("collections")
          .select("*", { count: "exact", head: true }).eq("created_by", userId),
        context.supabaseAdmin.from("notification_campaigns")
          .select("*", { count: "exact", head: true }).eq("created_by", userId),
        context.supabaseAdmin.from("translation_runs")
          .select("*", { count: "exact", head: true })
          .eq("requested_by", userId),
      ]);
      let held = 0;
      for (const result of counts) {
        if (result.error) throw result.error;
        held += result.count ?? 0;
      }

      // Revoked either way: a closed account should stop receiving pushes the
      // moment it is closed, not when the deletion path happens to cascade.
      await context.supabaseAdmin
        .from("push_tokens")
        .update({ is_active: false })
        .eq("user_id", userId);

      if (held === 0) {
        // Everything else this account owns is `on delete cascade`, so the
        // auth user is the only row that has to be named: saved products,
        // saved searches, watchlists, follows, notifications and push tokens
        // all go with it.
        const { error } = await context.supabaseAdmin.auth.admin.deleteUser(
          userId,
        );
        if (error) {
          throw new HttpError(
            500,
            "close_failed",
            "The account could not be deleted.",
          );
        }
        return noStore({ outcome: "deleted", held: 0 });
      }

      const { error: deactivateError } = await context.supabaseAdmin
        .from("profiles")
        .update({ is_active: false, is_public: false })
        .eq("id", userId);
      if (deactivateError) throw deactivateError;

      // Told to every administrator, because the products this account leaves
      // behind now have an inactive owner and somebody has to adopt them.
      const { data: administrators } = await context.supabaseAdmin
        .from("profiles")
        .select("id")
        .eq("role", "administrator")
        .eq("is_active", true);
      const name = profile.display_name ?? "A curator";
      if (administrators?.length) {
        await context.supabaseAdmin.from("notifications").insert(
          administrators.map((administrator) => ({
            user_id: administrator.id,
            deduplication_key: `account_closed:${userId}`,
            kind: "account_closed",
            title: `${name} closed their account`,
            body: `${held} item${held === 1 ? "" : "s"} still belong to them ` +
              `and need reassigning to an active curator.`,
            internal_path: "/admin/users",
            device_status: "pending",
          })),
        );
      }

      await context.supabaseAdmin.from("audit_events").insert({
        actor_id: userId,
        action: "account.close",
        entity_type: "profiles",
        entity_id: userId,
        after_value: { outcome: "deactivated", held },
      });

      return noStore({ outcome: "deactivated", held });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
