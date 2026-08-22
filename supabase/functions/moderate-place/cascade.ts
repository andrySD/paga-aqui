import {
  applyLocalRules,
  type BlockedField,
  type RejectReason,
} from "./local_rules.ts";
import { runGeminiJudge } from "./gemini_judge.ts";
import { runOpenAiModeration } from "./openai_moderation.ts";

export type CascadeOutcome =
  | {
    decision: "reject";
    httpStatus: 400 | 422;
    code: "validation_error" | "content_blocked";
    reasons: RejectReason[];
    fields: BlockedField[];
    /** Which cascade step rejected (for logs). */
    source: "local" | "openai" | "gemini";
    title: string;
    description: string;
  }
  | {
    decision: "allow";
    title: string;
    description: string;
    needsReview: boolean;
  };

export type CascadeDeps = {
  openaiApiKey: string;
  geminiApiKey: string;
  fetchImpl?: typeof fetch;
};

/**
 * Full cascade: local → OpenAI → Gemini.
 * Fail-soft: if no completed AI step rejected, allow with needsReview=true.
 */
export async function runModerationCascade(
  titleRaw: unknown,
  descriptionRaw: unknown,
  deps: CascadeDeps,
): Promise<CascadeOutcome> {
  const titlePreview = typeof titleRaw === "string" ? titleRaw.trim() : "";
  const descriptionPreview = typeof descriptionRaw === "string"
    ? descriptionRaw.trim()
    : "";

  const local = applyLocalRules(titleRaw, descriptionRaw);
  if (!local.ok) {
    return {
      decision: "reject",
      httpStatus: local.code === "validation_error" ? 400 : 422,
      code: local.code,
      reasons: local.reasons,
      fields: local.fields,
      source: "local",
      title: titlePreview,
      description: descriptionPreview,
    };
  }

  const { title, description } = local;
  const fetchImpl = deps.fetchImpl ?? fetch;

  const openai = await runOpenAiModeration(
    title,
    description,
    deps.openaiApiKey,
    fetchImpl,
  );
  if (openai.status === "flagged") {
    return {
      decision: "reject",
      httpStatus: 422,
      code: "content_blocked",
      reasons: openai.reasons,
      fields: openai.fields,
      source: "openai",
      title,
      description,
    };
  }

  const gemini = await runGeminiJudge(
    title,
    description,
    deps.geminiApiKey,
    fetchImpl,
  );
  if (gemini.status === "reject") {
    return {
      decision: "reject",
      httpStatus: 422,
      code: "content_blocked",
      reasons: gemini.reasons,
      fields: gemini.fields,
      source: "gemini",
      title,
      description,
    };
  }

  const openaiOk = openai.status === "clean";
  const geminiOk = gemini.status === "allow";
  const needsReview = !(openaiOk && geminiOk);

  return {
    decision: "allow",
    title,
    description,
    needsReview,
  };
}
