import { approvedMediaUrl } from "../_shared/media.ts";

/// Health of one stored gallery reference.
///
/// `needs_review` is deliberately separate from `missing`: a timeout, a refused
/// host, or a server error says nothing about whether the image still exists,
/// and the cleanup flow must never treat "we could not tell" as "it is gone".
type Health = "healthy" | "missing" | "needs_review";

/// Result of probing one image reference.
export interface Probe {
  health: Health;
  httpStatus: number | null;
  reason: string;
}

/// Concurrent probes.
///
/// ponytail: fixed width, not a rate limiter. Raise it if a scan of a large
/// catalogue becomes the bottleneck; a shared host budget would be the upgrade.
const probeWidth = 6;

const requestTimeoutMs = 8_000;

/// Probes one provider URL without downloading the image.
///
/// A HEAD is tried first because it costs a single round trip. Some CDNs refuse
/// it, so a refusal falls back to a one-byte ranged GET rather than being
/// reported as a missing image.
export async function probeUrl(value: string): Promise<Probe> {
  let url: URL;
  try {
    url = approvedMediaUrl(value);
  } catch {
    return {
      health: "needs_review",
      httpStatus: null,
      reason: "host_not_approved",
    };
  }

  const head = await sendProbe(url, "HEAD");
  if (head.reason !== "method_not_allowed") {
    return head;
  }
  return sendProbe(url, "GET");
}

async function sendProbe(url: URL, method: "HEAD" | "GET"): Promise<Probe> {
  let target = url;
  for (let redirect = 0; redirect < 3; redirect += 1) {
    let response: Response;
    try {
      response = await fetch(target, {
        method,
        redirect: "manual",
        headers: method === "GET"
          ? { accept: "image/*", range: "bytes=0-0" }
          : { accept: "image/*" },
        signal: AbortSignal.timeout(requestTimeoutMs),
      });
    } catch {
      return {
        health: "needs_review",
        httpStatus: null,
        reason: "unreachable",
      };
    }
    // A ranged GET keeps a body open even when it is one byte; releasing it
    // here stops the connection from being held for the whole scan.
    await response.body?.cancel();

    if (response.status >= 300 && response.status < 400) {
      const location = response.headers.get("location");
      if (!location) {
        return {
          health: "needs_review",
          httpStatus: response.status,
          reason: "redirect_without_location",
        };
      }
      try {
        target = approvedMediaUrl(new URL(location, target).toString());
      } catch {
        return {
          health: "needs_review",
          httpStatus: response.status,
          reason: "redirected_off_approved_host",
        };
      }
      continue;
    }

    if (response.status === 405 || response.status === 501) {
      return {
        health: "needs_review",
        httpStatus: response.status,
        reason: "method_not_allowed",
      };
    }
    if (response.status === 404 || response.status === 410) {
      return { health: "missing", httpStatus: response.status, reason: "gone" };
    }
    if (response.ok || response.status === 206) {
      return { health: "healthy", httpStatus: response.status, reason: "ok" };
    }
    return {
      health: "needs_review",
      httpStatus: response.status,
      reason: "unexpected_status",
    };
  }
  return {
    health: "needs_review",
    httpStatus: null,
    reason: "too_many_redirects",
  };
}

/// Runs [work] over [items] a fixed number at a time, preserving order.
export async function mapBounded<T, R>(
  items: readonly T[],
  work: (item: T) => Promise<R>,
): Promise<R[]> {
  const results: R[] = [];
  for (let start = 0; start < items.length; start += probeWidth) {
    const slice = items.slice(start, start + probeWidth);
    results.push(...await Promise.all(slice.map(work)));
  }
  return results;
}

/// Reads a URL's hostname when the URL is valid.
export function hostOf(value: string | null): string | null {
  if (!value) return null;
  try {
    return new URL(value).hostname;
  } catch {
    return null;
  }
}
