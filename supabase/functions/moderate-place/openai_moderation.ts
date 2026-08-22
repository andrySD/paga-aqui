import type { BlockedField, RejectReason } from "./local_rules.ts";

export type OpenAiModerationResult =
  | { status: "clean" }
  | { status: "flagged"; reasons: RejectReason[]; fields: BlockedField[] }
  | { status: "error" };

const TIMEOUT_MS = 4000;

/** Map OpenAI moderation categories to our coarse reasons. */
function reasonsFromCategories(
  categories: Record<string, boolean>,
): RejectReason[] {
  const reasons = new Set<RejectReason>();
  for (const [key, flagged] of Object.entries(categories)) {
    if (!flagged) continue;
    const k = key.toLowerCase();
    if (
      k.includes("hate") ||
      k.includes("harassment") ||
      k.includes("sexual") ||
      k.includes("violence") ||
      k.includes("self-harm") ||
      k.includes("illicit")
    ) {
      reasons.add("offensive");
    } else {
      reasons.add("other");
    }
  }
  if (reasons.size === 0) reasons.add("offensive");
  return [...reasons];
}

type ModerationResultRow = {
  flagged?: boolean;
  categories?: Record<string, boolean>;
};

/**
 * Call OpenAI omni-moderation-latest on title and description separately
 * (single request, array input) so rejects can target the right field.
 */
export async function runOpenAiModeration(
  title: string,
  description: string,
  apiKey: string,
  fetchImpl: typeof fetch = fetch,
): Promise<OpenAiModerationResult> {
  if (!apiKey) return { status: "error" };

  const inputs: string[] = [title];
  const inputFields: BlockedField[] = ["title"];
  if (description.trim()) {
    inputs.push(description);
    inputFields.push("description");
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  try {
    const res = await fetchImpl("https://api.openai.com/v1/moderations", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: "omni-moderation-latest",
        input: inputs,
      }),
      signal: controller.signal,
    });
    if (!res.ok) {
      const body = await res.text();
      console.error(
        "openai moderation http",
        res.status,
        body.slice(0, 300),
      );
      return { status: "error" };
    }
    const data = await res.json() as {
      results?: ModerationResultRow[];
    };
    const results = data.results;
    if (!results || results.length === 0) return { status: "error" };

    const fields: BlockedField[] = [];
    const reasons = new Set<RejectReason>();
    for (let i = 0; i < inputFields.length; i++) {
      const row = results[i];
      if (!row?.flagged) continue;
      fields.push(inputFields[i]!);
      for (const r of reasonsFromCategories(row.categories ?? {})) {
        reasons.add(r);
      }
    }

    if (fields.length === 0) {
      return { status: "clean" };
    }
    return {
      status: "flagged",
      reasons: [...reasons],
      fields,
    };
  } catch (e) {
    console.error("openai moderation error", e);
    return { status: "error" };
  } finally {
    clearTimeout(timer);
  }
}
