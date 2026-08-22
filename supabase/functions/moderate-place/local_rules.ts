/** Local length + blocklist checks (no network). */

export const TITLE_MAX_LENGTH = 80;
export const DESCRIPTION_MAX_LENGTH = 500;

/** Coarse reject reasons returned to the client (never model dumps). */
export type RejectReason = "political" | "offensive" | "other";

/** Which input fields triggered the reject. */
export type BlockedField = "title" | "description";

export type LocalRulesResult =
  | { ok: true; title: string; description: string }
  | {
    ok: false;
    reasons: RejectReason[];
    code: "validation_error" | "content_blocked";
    fields: BlockedField[];
  };

/** Obvious abuse / slurs — space-aware match. */
const OFFENSIVE_BLOCKLIST: readonly string[] = [
  "hijo de puta",
  "hija de puta",
  "hijueputa",
  "singao",
  "singa'o",
  "singá",
  "singa",
  "comemierda",
  "come mierda",
  "me cago en tu madre",
  "me cago en",
  "cago en tu",
  "maricón",
  "maricon",
  "puto",
  "puta",
  "cabron",
  "cabrón",
  "coño",
  "cono de madre",
  "cojones",
  "pinga",
  "carajo",
  "maldito",
  "maldita",
  "idiota",
  "imbécil",
  "imbecil",
  "estupido",
  "estúpido",
  "pendejo",
  "pendeja",
  "gilipollas",
  "nigger",
  "nigga",
  "faggot",
  "fuck you",
  "motherfucker",
];

/**
 * Political ideology / slogans — matched after evasion collapse
 * (leet + strip punctuation). Keep focused to avoid business FP.
 */
const POLITICAL_BLOCKLIST: readonly string[] = [
  "comunista",
  "comunistas",
  "comunismo",
  "castrista",
  "castrismo",
  "fidelista",
  "fidelismo",
  "patriayvida",
  "patria y vida",
  "vivacastro",
  "vivafidel",
  "abajo fidel",
  "abajo castro",
  // Cuban government / dictatorship slogans (phrase-level to avoid business FP).
  "dictadura",
  "dictaduras",
  "dictador",
  "dictadores",
  "tirania",
  "tiranias",
  "tirano",
  "tiranos",
  "gobierno cubano",
  "regimen cubano",
  "regimen de cuba",
  "abajo el gobierno",
  "abajo la dictadura",
  "abajo el regimen",
  "fidel castro",
  "raul castro",
  "diaz canel",
  "diazcanel",
  "miguel diaz canel",
  "partido comunista",
];

/** Soft normalize: lowercase, accents, collapse whitespace. */
export function normalizeForMatch(text: string): string {
  return text
    .toLowerCase()
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * Hard collapse for evasion: leet digits + drop non-letters.
 * "c0m.u.n&sta" → "comunsta"
 */
export function collapseForEvasion(text: string): string {
  return normalizeForMatch(text)
    .replace(/0/g, "o")
    .replace(/1/g, "i")
    .replace(/3/g, "e")
    .replace(/4/g, "a")
    .replace(/5/g, "s")
    .replace(/7/g, "t")
    .replace(/@/g, "a")
    .replace(/\$/g, "s")
    .replace(/[^a-z]/g, "");
}

function stripVowels(text: string): string {
  return text.replace(/[aeiou]/g, "");
}

function containsOffensive(text: string): boolean {
  const normalized = normalizeForMatch(text);
  if (!normalized) return false;
  return OFFENSIVE_BLOCKLIST.some((term) => {
    const t = normalizeForMatch(term);
    return t.length > 0 && normalized.includes(t);
  });
}

/**
 * Political match resists punctuation/leet. Also compares vowel-stripped
 * stems so "comunsta" (missing i) still hits "comunista".
 */
export function containsPolitical(text: string): boolean {
  const collapsed = collapseForEvasion(text);
  if (!collapsed) return false;
  const collapsedNoVowels = stripVowels(collapsed);

  return POLITICAL_BLOCKLIST.some((term) => {
    const t = collapseForEvasion(term);
    if (!t) return false;
    if (collapsed.includes(t)) return true;
    const stem = stripVowels(t);
    // Require a reasonably specific consonant skeleton (avoids "común" FP).
    return stem.length >= 5 && collapsedNoVowels.includes(stem);
  });
}

function reasonsForText(text: string): RejectReason[] {
  const reasons: RejectReason[] = [];
  if (containsOffensive(text)) reasons.push("offensive");
  if (containsPolitical(text)) reasons.push("political");
  return reasons;
}

/**
 * Validate and normalize title/description.
 * Empty title → validation_error. Over length / blocklist → content_blocked.
 * Blocklist is checked per field so the client can highlight the right input.
 */
export function applyLocalRules(
  titleRaw: unknown,
  descriptionRaw: unknown,
): LocalRulesResult {
  const title = typeof titleRaw === "string" ? titleRaw.trim() : "";
  const description =
    typeof descriptionRaw === "string" ? descriptionRaw.trim() : "";

  if (!title) {
    return {
      ok: false,
      reasons: ["other"],
      code: "validation_error",
      fields: ["title"],
    };
  }
  if (title.length > TITLE_MAX_LENGTH) {
    return {
      ok: false,
      reasons: ["other"],
      code: "validation_error",
      fields: ["title"],
    };
  }
  if (description.length > DESCRIPTION_MAX_LENGTH) {
    return {
      ok: false,
      reasons: ["other"],
      code: "validation_error",
      fields: ["description"],
    };
  }

  const titleReasons = reasonsForText(title);
  const descriptionReasons = description ? reasonsForText(description) : [];
  const fields: BlockedField[] = [];
  if (titleReasons.length > 0) fields.push("title");
  if (descriptionReasons.length > 0) fields.push("description");

  if (fields.length > 0) {
    const reasons = [...new Set([...titleReasons, ...descriptionReasons])];
    return {
      ok: false,
      reasons,
      code: "content_blocked",
      fields,
    };
  }

  return { ok: true, title, description };
}
