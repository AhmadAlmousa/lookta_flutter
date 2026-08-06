/// The one place a deployment secret is read, and the seam tests replace.
///
/// This is its own module rather than a corner of `ai_text.ts` because three
/// modules read secrets and none of them should have to import a chat-completion
/// adapter to do it.

/// Where [readEnv] currently looks. Replaced only by [stubEnvironment].
let environmentSource: (name: string) => string | undefined = readProcessEnv;

function readProcessEnv(name: string): string | undefined {
  try {
    return Deno.env.get(name);
  } catch {
    // `Deno.env.get` throws `NotCapable` without `--allow-env`, and the Edge
    // Function tests are run with **no permissions at all** on purpose — the
    // README's reasoning is that a suite which has to be granted something
    // will eventually be run without it and misreport.
    //
    // An absent secret and an unreadable one mean the same thing to every
    // caller here: there is no configured value, fall back.
    return undefined;
  }
}

/// Reads a deployment secret, tolerating a runtime that forbids the read.
export function readEnv(name: string): string | undefined {
  return environmentSource(name);
}

/// Makes [readEnv] report [values] and nothing else, for one test.
///
/// Tests used to stage a fake key with `Deno.env.set`, which is itself gated on
/// `--allow-env` — a *write* no try/catch can absorb, unlike the read above. So
/// ten tests in this directory failed under the zero-permission run CI performs,
/// and the only fixes were to grant the suite the permission it exists to prove
/// it doesn't need, or to stop writing real process state. This is the second.
///
/// Returns the function that restores the real environment. Call it in a
/// `finally`, so a failing assertion cannot leak a fake key into the next test.
export function stubEnvironment(
  values: Record<string, string>,
): () => void {
  const previous = environmentSource;
  environmentSource = (name) => values[name];
  return () => {
    environmentSource = previous;
  };
}
