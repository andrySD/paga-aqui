import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import {
  inferFieldsFromNonEmpty,
  parseFieldsStrict,
  runGeminiJudge,
} from "./gemini_judge.ts";

Deno.test("parseFieldsStrict: empty when missing", () => {
  assertEquals(parseFieldsStrict(undefined), []);
  assertEquals(parseFieldsStrict(null), []);
  assertEquals(parseFieldsStrict("title"), []);
});

Deno.test("parseFieldsStrict: keeps description only", () => {
  assertEquals(parseFieldsStrict(["description"]), ["description"]);
});

Deno.test("inferFieldsFromNonEmpty: description only when title empty", () => {
  assertEquals(inferFieldsFromNonEmpty("", "Patria y vida"), ["description"]);
});

Deno.test("inferFieldsFromNonEmpty: both filled → empty (needs re-ask)", () => {
  assertEquals(inferFieldsFromNonEmpty("Sibarita", "Patria y vida"), []);
});

Deno.test(
  "gemini: reject without fields + both filled → attribution call",
  async () => {
    let calls = 0;
    const fetchImpl = ((_input: string | URL | Request, _init?: RequestInit) => {
      calls++;
      if (calls === 1) {
        return Promise.resolve(
          new Response(
            JSON.stringify({
              candidates: [{
                content: {
                  parts: [{
                    text: JSON.stringify({
                      allowed: false,
                      reasons: ["political"],
                      // fields omitted — regression that blamed title
                    }),
                  }],
                },
              }],
            }),
            { status: 200 },
          ),
        );
      }
      return Promise.resolve(
        new Response(
          JSON.stringify({
            candidates: [{
              content: {
                parts: [{
                  text: JSON.stringify({ fields: ["description"] }),
                }],
              },
            }],
          }),
          { status: 200 },
        ),
      );
    }) as typeof fetch;

    const out = await runGeminiJudge(
      "Sibarita",
      "Patria y vida",
      "g-test",
      fetchImpl,
    );
    assertEquals(out.status, "reject");
    if (out.status === "reject") {
      assertEquals(out.fields, ["description"]);
      assertEquals(out.reasons, ["political"]);
    }
    assertEquals(calls, 2);
  },
);

Deno.test(
  "gemini: reject with fields description does not re-ask",
  async () => {
    let calls = 0;
    const fetchImpl = ((_input: string | URL | Request, _init?: RequestInit) => {
      calls++;
      return Promise.resolve(
        new Response(
          JSON.stringify({
            candidates: [{
              content: {
                parts: [{
                  text: JSON.stringify({
                    allowed: false,
                    reasons: ["political"],
                    fields: ["description"],
                  }),
                }],
              },
            }],
          }),
          { status: 200 },
        ),
      );
    }) as typeof fetch;

    const out = await runGeminiJudge(
      "Sibarita",
      "Patria y vida",
      "g-test",
      fetchImpl,
    );
    assertEquals(out.status, "reject");
    if (out.status === "reject") {
      assertEquals(out.fields, ["description"]);
    }
    assertEquals(calls, 1);
  },
);
