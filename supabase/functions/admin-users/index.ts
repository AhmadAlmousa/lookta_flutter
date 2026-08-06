import { withSupabase } from "@supabase/server";

import type { Database, Json } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import {
  optionalString,
  requiredString,
  requiredUuid,
} from "../_shared/validation.ts";

type AppRole = Database["public"]["Enums"]["app_role"];

const roles = new Set<AppRole>([
  "shopper",
  "curator",
  "administrator",
]);

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const actorId = userIdFromClaims(context.userClaims);
      await requireRole(context.supabaseAdmin, actorId, ["administrator"]);

      const action = requiredString(body, "action", 40);
      const userId = requiredUuid(body, "user_id");
      if (
        userId === actorId &&
        ["set_role", "set_active"].includes(action)
      ) {
        throw new HttpError(
          400,
          "self_authorization_change",
          "Administrators cannot change their own role or active state.",
        );
      }

      let result: Record<string, Json | undefined>;
      if (action === "set_role") {
        const roleValue = requiredString(body, "role", 20);
        if (!roles.has(roleValue as AppRole)) {
          throw new HttpError(400, "invalid_role", "The role is invalid.");
        }
        const role = roleValue as AppRole;
        const { error } = await context.supabaseAdmin
          .from("profiles")
          .update({ role })
          .eq("id", userId);
        if (error) throw error;
        result = { role };
      } else if (action === "set_active") {
        if (typeof body.is_active !== "boolean") {
          throw new HttpError(
            400,
            "invalid_input",
            "is_active must be a boolean.",
          );
        }
        const { error } = await context.supabaseAdmin
          .from("profiles")
          .update({ is_active: body.is_active })
          .eq("id", userId);
        if (error) throw error;
        result = { is_active: body.is_active };
      } else if (action === "update_profile") {
        const displayName = requiredString(body, "display_name", 120);
        const bio = optionalString(body, "bio", 1_000) ?? null;
        const { error } = await context.supabaseAdmin
          .from("profiles")
          .update({ display_name: displayName, bio })
          .eq("id", userId);
        if (error) throw error;
        result = { display_name: displayName, bio };
      } else if (action === "recovery_link") {
        const { data: userData, error: userError } = await context.supabaseAdmin
          .auth.admin.getUserById(userId);
        if (userError || !userData.user.email) {
          throw new HttpError(404, "user_not_found", "User email not found.");
        }
        const redirectTo = Deno.env.get("LOOKTA_AUTH_REDIRECT_URL");
        if (!redirectTo || new URL(redirectTo).protocol !== "https:") {
          throw new HttpError(
            503,
            "auth_redirect_not_configured",
            "The recovery redirect is not configured.",
          );
        }
        const { data, error } = await context.supabaseAdmin.auth.admin
          .generateLink({
            type: "recovery",
            email: userData.user.email,
            options: { redirectTo },
          });
        if (error) throw error;
        result = {
          recovery_link: data.properties.action_link,
          expires_quickly: true,
        };
      } else if (action === "reassign_products") {
        // `products.owner_id` is `on delete restrict` against `profiles`, so a
        // curator who closes their account leaves their products behind with
        // an inactive owner. This is how they find a new one: the catalogue
        // keeps every entry, and the person answering for it is real again.
        const recipientId = requiredUuid(body, "recipient_id");
        if (recipientId === userId) {
          throw new HttpError(
            400,
            "same_owner",
            "Choose a different curator to receive the products.",
          );
        }
        const { data: recipient, error: recipientError } = await context
          .supabaseAdmin
          .from("profiles")
          .select("id,role,is_active")
          .eq("id", recipientId)
          .maybeSingle();
        if (recipientError) throw recipientError;
        // An inactive or shopper recipient would move the problem rather than
        // solve it: the products would still have nobody able to edit them.
        if (
          !recipient?.is_active ||
          !["curator", "administrator"].includes(recipient.role ?? "")
        ) {
          throw new HttpError(
            400,
            "invalid_recipient",
            "Products can only move to an active curator or administrator.",
          );
        }
        const { data: moved, error } = await context.supabaseAdmin
          .from("products")
          .update({ owner_id: recipientId })
          .eq("owner_id", userId)
          .select("id");
        if (error) throw error;
        result = { reassigned: moved?.length ?? 0, recipient_id: recipientId };
      } else {
        throw new HttpError(
          400,
          "invalid_action",
          "The action is not supported.",
        );
      }

      await context.supabaseAdmin.from("audit_events").insert({
        actor_id: actorId,
        action: `user.${action}`,
        entity_type: "profile",
        entity_id: userId,
        after_value: action === "recovery_link"
          ? { recovery_link_generated: true }
          : result,
      });
      return noStore({ user_id: userId, result });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
