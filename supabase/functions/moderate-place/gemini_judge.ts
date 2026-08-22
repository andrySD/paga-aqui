import type { RejectReason } from "./local_rules.ts";
import type { BlockedField } from "./local_rules.ts";
import {
  buildGeminiFieldAttributionPrompt,
  buildGeminiUserPrompt,
  GEMINI_POLICY_SYSTEM,
} from "./policy.ts";

export type GeminiJudgeResult =
  | { status: "allow" }
  | { status: "reject"; reasons: RejectReason[]; fields: BlockedField[] }
  | { status: "error" };

const TIMEOUT_MS = 4000;
const MODEL = "gemini-3.5-flash-lite";

function parseReasons(raw: unknown): RejectReason[] {
  if (!Array.isArray(raw)) return ["other"];
  const out: RejectReason[] = [];
  for (const r of raw) {
    if (r === "political" || r === "offensive" || r === "other") {
      out.push(r);
    }
  }
  return out.length > 0 ? out : ["other"];
}

/** Parse model fields with no silent default to title. */
export function parseFieldsStrict(raw: unknown): BlockedField[] {
  if (!Array.isArray(raw)) return [];
  const out: BlockedField[] = [];
  for (const f of raw) {
    if (f === "title" || f === "description") {
      if (!out.includes(f)) out.push(f);
    }
  }
  return out;
}

/**
 * When the model omits fields, attribute to the only non-empty input.
 * If both are non-empty, leave empty so the caller can re-ask.
 */
export function inferFieldsFromNonEmpty(
  title: string,
  description: string,
): BlockedField[] {
  const hasTitle = title.trim().length > 0;
  const hasDescription = description.trim().length > 0;
  if (hasTitle && !hasDescription) return ["title"];
  if (!hasTitle && hasDescription) return ["description"];
  return [];
}

async function attributeBlockedFields(
  title: string,
  description: string,
  apiKey: string,
  fetchImpl: typeof fetch,
): Promise<BlockedField[]> {
  const inferred = inferFieldsFromNonEmpty(title, description);
  if (inferred.length > 0) return inferred;

  const url =
    `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${
      encodeURIComponent(apiKey)
    }`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  try {
    const res = await fetchImpl(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [{
          role: "user",
          parts: [{
            text: buildGeminiFieldAttributionPrompt(title, description),
          }],
        }],
        generationConfig: { responseMimeType: "application/json" },
      }),
      signal: controller.signal,
    });
    if (!res.ok) return ["title", "description"];
    const data = await res.json() as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const text = data.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) return ["title", "description"];
    try {
      const parsed = JSON.parse(text) as { fields?: unknown };
      const fields = parseFieldsStrict(parsed.fields);
      return fields.length > 0 ? fields : ["title", "description"];
    } catch {
      return ["title", "description"];
    }
  } catch {
    return ["title", "description"];
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Gemini policy-as-prompt JSON judge for politics + nuance.
 */
export async function runGeminiJudge(
  title: string,
  description: string,
  apiKey: string,
  fetchImpl: typeof fetch = fetch,
): Promise<GeminiJudgeResult> {
  if (!apiKey) return { status: "error" };

  const url =
    `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${
      encodeURIComponent(apiKey)
    }`;

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  try {
    const res = await fetchImpl(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: GEMINI_POLICY_SYSTEM }],
        },
        contents: [
          {
            role: "user",
            parts: [{ text: buildGeminiUserPrompt(title, description) }],
          },
        ],
        generationConfig: {
          // gemini-3.5-flash-lite ignores custom temperature; keep JSON only.
          responseMimeType: "application/json",
        },
      }),
      signal: controller.signal,
    });
    if (!res.ok) {
      console.error("gemini judge http", res.status, await res.text());
      return { status: "error" };
    }
    const data = await res.json() as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const text = data.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) return { status: "error" };

    let parsed: { allowed?: boolean; reasons?: unknown; fields?: unknown };
    try {
      parsed = JSON.parse(text) as {
        allowed?: boolean;
        reasons?: unknown;
        fields?: unknown;
      };
    } catch {
      console.error("gemini judge bad json", text);
      return { status: "error" };
    }

    if (parsed.allowed === true) {
      return { status: "allow" };
    }
    if (parsed.allowed === false) {
      const reasons = parseReasons(parsed.reasons);
      let fields = parseFieldsStrict(parsed.fields);
      if (fields.length === 0) {
        fields = await attributeBlockedFields(
          title,
          description,
          apiKey,
          fetchImpl,
        );
      }
      return { status: "reject", reasons, fields };
    }
    return { status: "error" };
  } catch (e) {
    console.error("gemini judge error", e);
    return { status: "error" };
  } finally {
    clearTimeout(timer);
  }
}
