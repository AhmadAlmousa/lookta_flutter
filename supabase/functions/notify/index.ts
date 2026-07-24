import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import { sendFirebaseMessage } from "../_shared/firebase.ts";
import { errorResponse, noStore, requirePost } from "../_shared/http.ts";

export default {
  fetch: withSupabase<Database>(
    { auth: "secret" },
    async (request, context) => {
      try {
        requirePost(request);
        const { data: notifications, error } = await context.supabaseAdmin
          .from("notifications")
          .select("id,user_id,title,body,internal_path")
          .eq("device_status", "pending")
          .order("created_at")
          .limit(50);
        if (error) throw error;

        let sent = 0;
        let failed = 0;
        for (const notification of notifications ?? []) {
          const { data: tokens } = await context.supabaseAdmin
            .from("push_tokens")
            .select("id,token")
            .eq("user_id", notification.user_id)
            .eq("is_active", true)
            .limit(10);

          let notificationSent = false;
          for (const target of tokens ?? []) {
            const result = await sendFirebaseMessage({
              token: target.token,
              title: notification.title,
              body: notification.body,
              internalPath: notification.internal_path,
            });
            notificationSent ||= result.ok;
            if (result.invalidToken) {
              await context.supabaseAdmin
                .from("push_tokens")
                .update({
                  is_active: false,
                  invalidated_at: new Date().toISOString(),
                })
                .eq("id", target.id);
            }
          }

          await context.supabaseAdmin
            .from("notifications")
            .update({
              device_status: notificationSent ? "sent" : "failed",
              device_error: notificationSent
                ? null
                : "No active token accepted.",
            })
            .eq("id", notification.id);
          notificationSent ? sent += 1 : failed += 1;
        }

        return noStore({ scanned: notifications?.length ?? 0, sent, failed });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
