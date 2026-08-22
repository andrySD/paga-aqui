import {
  assertEquals,
  assertRejects,
} from "https://deno.land/std@0.224.0/assert/mod.ts";
import { applyLocalRules } from "./local_rules.ts";
import { runModerationCascade } from "./cascade.ts";

Deno.test("local: empty title is validation_error", () => {
  const r = applyLocalRules("   ", "ok");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.code, "validation_error");
  }
});

Deno.test("local: over-length title is validation_error", () => {
  const r = applyLocalRules("x".repeat(81), "");
  assertEquals(r.ok, false);
  if (!r.ok) assertEquals(r.code, "validation_error");
});

Deno.test("local: blocklist → content_blocked offensive", () => {
  const r = applyLocalRules("Cafetería hijo de puta", "");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.code, "content_blocked");
    assertEquals(r.reasons, ["offensive"]);
    assertEquals(r.fields, ["title"]);
  }
});

Deno.test("local: blocklist on description only", () => {
  const r = applyLocalRules("Cafetería El Faro", "texto puta aqui");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.code, "content_blocked");
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: obfuscated comunista in description is political", () => {
  const r = applyLocalRules("Sibarita", "pero c0m.u.n&sta");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.code, "content_blocked");
    assertEquals(r.reasons, ["political"]);
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: plain comunista is political", () => {
  const r = applyLocalRules("Cafe", "somos comunistas");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons.includes("political"), true);
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: dictadura in description is political", () => {
  const r = applyLocalRules("Sibarita", "abajo la dictadura");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons, ["political"]);
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: gobierno cubano in title is political", () => {
  const r = applyLocalRules("Cafe gobierno cubano", "Aceptamos Transfermóvil");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons.includes("political"), true);
    assertEquals(r.fields, ["title"]);
  }
});

Deno.test("local: diaz canel leet in description is political", () => {
  const r = applyLocalRules("Cafe Centro", "viva d1az c4nel");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons, ["political"]);
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: obfuscated dictadura is political", () => {
  const r = applyLocalRules("Cafe", "d1ct4dur4 cubana");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons, ["political"]);
    assertEquals(r.fields, ["description"]);
  }
});

Deno.test("local: fidel castro in title is political", () => {
  const r = applyLocalRules("Bar Fidel Castro", "Aceptamos Transfermóvil");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.reasons.includes("political"), true);
    assertEquals(r.fields, ["title"]);
  }
});

Deno.test("local: normal business not political FP", () => {
  const r = applyLocalRules("Comunidad La Esperanza", "Aceptamos Transfermóvil");
  assertEquals(r.ok, true);
});

Deno.test("local: sabor cubano is not gobierno cubano FP", () => {
  const r = applyLocalRules("Sabor Cubano", "Comida criolla, Zanja 123");
  assertEquals(r.ok, true);
});

Deno.test("local: blocklist on both fields", () => {
  const r = applyLocalRules("puta cafe", "singao");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.fields, ["title", "description"]);
  }
});

Deno.test("local: cuban slur singao is blocked before AI", () => {
  const r = applyLocalRules("singao", "");
  assertEquals(r.ok, false);
  if (!r.ok) {
    assertEquals(r.code, "content_blocked");
    assertEquals(r.reasons, ["offensive"]);
  }
});

Deno.test("local: normal business allowed", () => {
  const r = applyLocalRules("Cafetería El Faro", "Aceptamos Transfermóvil");
  assertEquals(r.ok, true);
  if (r.ok) {
    assertEquals(r.title, "Cafetería El Faro");
  }
});

function mockFetch(handler: (url: string, init?: RequestInit) => Response) {
  return (input: string | URL | Request, init?: RequestInit) => {
    const url = typeof input === "string"
      ? input
      : input instanceof URL
      ? input.toString()
      : input.url;
    return Promise.resolve(handler(url, init));
  };
}

Deno.test("cascade: OpenAI flagged rejects without Gemini", async () => {
  let geminiCalled = false;
  const fetchImpl = mockFetch((url) => {
    if (url.includes("openai.com")) {
      return new Response(
        JSON.stringify({
          results: [{
            flagged: true,
            categories: { hate: true, harassment: false },
          }],
        }),
        { status: 200 },
      );
    }
    geminiCalled = true;
    return new Response("{}", { status: 500 });
  });

  const out = await runModerationCascade("hate text", "", {
    openaiApiKey: "sk-test",
    geminiApiKey: "g-test",
    fetchImpl: fetchImpl as typeof fetch,
  });
  assertEquals(out.decision, "reject");
  if (out.decision === "reject") {
    assertEquals(out.httpStatus, 422);
    assertEquals(out.code, "content_blocked");
    assertEquals(out.source, "openai");
  }
  assertEquals(geminiCalled, false);
});

Deno.test("cascade: Gemini political reject", async () => {
  const fetchImpl = mockFetch((url) => {
    if (url.includes("openai.com")) {
      return new Response(
        JSON.stringify({ results: [{ flagged: false, categories: {} }] }),
        { status: 200 },
      );
    }
    return new Response(
      JSON.stringify({
        candidates: [{
          content: {
            parts: [{
              text: JSON.stringify({
                allowed: false,
                reasons: ["political"],
              }),
            }],
          },
        }],
      }),
      { status: 200 },
    );
  });

  const out = await runModerationCascade("Viva el partido X", "", {
    openaiApiKey: "sk-test",
    geminiApiKey: "g-test",
    fetchImpl: fetchImpl as typeof fetch,
  });
  assertEquals(out.decision, "reject");
  if (out.decision === "reject") {
    assertEquals(out.reasons, ["political"]);
    assertEquals(out.source, "gemini");
    assertEquals(out.title, "Viva el partido X");
  }
});

Deno.test("cascade: both AI fail → allow with needsReview", async () => {
  const fetchImpl = mockFetch(() => new Response("down", { status: 503 }));

  const out = await runModerationCascade("Cafetería El Faro", "ok", {
    openaiApiKey: "sk-test",
    geminiApiKey: "g-test",
    fetchImpl: fetchImpl as typeof fetch,
  });
  assertEquals(out.decision, "allow");
  if (out.decision === "allow") {
    assertEquals(out.needsReview, true);
  }
});

Deno.test("cascade: both AI clean → allow needsReview false", async () => {
  const fetchImpl = mockFetch((url) => {
    if (url.includes("openai.com")) {
      return new Response(
        JSON.stringify({ results: [{ flagged: false, categories: {} }] }),
        { status: 200 },
      );
    }
    return new Response(
      JSON.stringify({
        candidates: [{
          content: {
            parts: [{ text: JSON.stringify({ allowed: true, reasons: [] }) }],
          },
        }],
      }),
      { status: 200 },
    );
  });

  const out = await runModerationCascade("Farmacia Centro", "", {
    openaiApiKey: "sk-test",
    geminiApiKey: "g-test",
    fetchImpl: fetchImpl as typeof fetch,
  });
  assertEquals(out.decision, "allow");
  if (out.decision === "allow") {
    assertEquals(out.needsReview, false);
  }
});

// Silence unused import if assertRejects unused
void assertRejects;
