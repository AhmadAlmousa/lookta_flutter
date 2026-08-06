import { withSupabase } from "@supabase/server";

import {
  authorizationCodeFrom,
  authorizationUrl,
  connectGrant,
} from "../_shared/aliexpress_ds.ts";
import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { requiredString } from "../_shared/validation.ts";

/// Exchanges an AliExpress authorization code for the Dropshipping grant.
///
/// Decision 26 declined AliExpress as a shopper identity provider, so there is
/// exactly one grant, held by one operations account, and this is the only way
/// it is created or restored. That is also why there is **no public callback
/// endpoint**: an administrator opens the authorization URL, copies the `code`
/// the redirect leaves in the address bar, and posts it here over their own
/// authenticated session. A pasted code needs no `state` nonce, no browser
/// redirect handling, and adds no unauthenticated surface that touches a
/// credential.
///
/// Reading connection state does not go through here — `provider_grant_status`
/// is a plain RPC, because it deliberately cannot return a token.
export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const userId = userIdFromClaims(context.userClaims);
      await requireRole(context.supabaseAdmin, userId, ["administrator"]);

      // Asking where to authorize is the step before pasting a code, and it
      // needs the same administrator check: the client identifier is public,
      // but naming which application this deployment speaks for is not
      // something an anonymous caller should be able to ask.
      if (body.action === "authorization_url") {
        return noStore({ authorization_url: authorizationUrl() });
      }

      // Accepts the whole redirect URL as well as a bare code, because that is
      // what an operator has in their clipboard.
      const code = authorizationCodeFrom(requiredString(body, "code", 2_048));
      const grant = await connectGrant(context.supabaseAdmin, code);

      return noStore({
        connected_account: grant.account,
        refresh_expires_at: grant.refreshExpiresAt === null
          ? null
          : new Date(grant.refreshExpiresAt).toISOString(),
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
