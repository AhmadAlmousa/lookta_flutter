import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";

/// Lists the Gemini models an administrator may select on `/admin/ai`.
///
/// This exists only to populate a dropdown, and it exists on the server for one
/// reason: `models.list` needs a Gemini API key, and the key in the Android app
/// is deliberately restricted to Firebase APIs. Shipping a second, unrestricted
/// key to do this would hand every installed copy of the app the ability to
/// enumerate — and spend — on our Gemini project.
///
/// Generation itself does not come through here. The client calls Gemini through
/// the Firebase AI Logic SDK, authenticated by App Check.
export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const userId = userIdFromClaims(context.userClaims);
      await requireRole(context.supabaseAdmin, userId, ["administrator"]);

      const apiKey = Deno.env.get("LOOKTA_GEMINI_API_KEY");
      if (!apiKey) {
        throw new HttpError(
          503,
          "provider_not_configured",
          "No Gemini key is configured for this deployment.",
        );
      }

      const models = await listModels(apiKey);
      return noStore({ models });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};

/// One selectable model, as the administrator sees it.
interface ModelOption {
  name: string;
  displayName: string;
  inputTokenLimit: number;
  outputTokenLimit: number;
}

/// Reads the catalogue and keeps the models this app can actually use.
///
/// Two filters, both load-bearing. `generateContent` drops the embedding and
/// text-to-speech entries, which cannot answer an assist action at all. The
/// `gemini-` prefix drops everything the editorial prompts were never written
/// for.
///
/// What this cannot tell you is whether a model will *serve* you: the retired
/// 2.5 flash models are still listed here and return 404 "no longer available
/// to new users" on the first real call. That is why `/admin/ai` offers a test
/// button beside this list rather than treating a listed model as a working one.
async function listModels(apiKey: string): Promise<ModelOption[]> {
  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models?pageSize=1000&key=${apiKey}`,
    { signal: AbortSignal.timeout(15_000) },
  );
  if (!response.ok) {
    console.error("models.list failed", response.status);
    throw new HttpError(
      502,
      "provider_error",
      "The model catalogue could not be read.",
    );
  }

  const body = await response.json() as {
    models?: {
      name?: string;
      displayName?: string;
      inputTokenLimit?: number;
      outputTokenLimit?: number;
      supportedGenerationMethods?: string[];
    }[];
  };

  return (body.models ?? [])
    .filter((model) =>
      model.supportedGenerationMethods?.includes("generateContent") &&
      model.name?.startsWith("models/gemini-")
    )
    .map((model) => ({
      name: model.name!.replace("models/", ""),
      displayName: model.displayName ?? model.name!.replace("models/", ""),
      inputTokenLimit: model.inputTokenLimit ?? 0,
      outputTokenLimit: model.outputTokenLimit ?? 0,
    }))
    .sort((left, right) => left.name.localeCompare(right.name));
}
