---
name: flutter-testing
description: "Trigger: test, flutter test, unit test, widget test, edge case, adversarial, bug, fallo. Attack uncovered flows; if a real bug surfaces, fix production code/UI — do not weaken the test."
---

# Flutter testing — adversarial (paga-aqui)

Tests must **hunt failures** in uncovered flows. A green happy path alone is a failed suite. If a test exposes a real product bug, **fix the code/UI** — never “fix” the test to match broken behavior.

## Activation Contract

Apply when writing, extending, or reviewing any test under `test/`, or when a feature/PR claims “tests added”.

## Hard Rules

- **Happy path is not enough.** Cover failure / empty / race / invariant cases that matter.
- **Hunt gaps:** read the implementation and invent flows the current tests do **not** exercise (auth flip mid-flight, double tap, stale cache, signed-out, empty vs error).
- Prefer **behavior + invariants** over mirroring implementation line-by-line.
- Assert **what must not happen** (cleared cache, resurrected user, snack on auth sync, etc.).
- Fake/stub at repository or provider boundaries; no real Supabase/network in unit tests.
- Name tests by **scenario risk** (`keeps cache on sync failure`), not method name alone.
- Run with `fvm flutter test <path>`. Fix flakes with deterministic fakes — do not delete the assertion.
- Absolute imports: `package:paga_aqui/...`.

### When a test fails

| Diagnosis | Action |
| --- | --- |
| Product/UI/bloc bug (wrong invariant) | **Fix production code** (and UI if needed); keep the failing assert |
| Test harness flake / bad fake / race in test | Fix the **test** setup; keep the invariant |
| Spec ambiguous | Ask once; default to user-visible safety (stale-but-present, no auth bleed) |

Never weaken or delete an assert just to get green.

## Decision Gates

| Target | Minimum aggressive coverage |
| --- | --- |
| Bloc/Cubit handler | Success + failure + empty; auth cleared mid-flight if applicable |
| Local cache / sync | Stale-on-failure; per-user isolation; no wipe on error |
| Repository cloud-first write | Cloud fail → local unchanged; success → local updated |
| Widget / dialog | Loading, error snack, disabled-while-busy, signed-out gate |
| Pure helper / framing | Boundary + invalid / out-of-range |
| Platform channel codec | Encode/decode; null/malformed if realistic |

Reject the suite if it only asserts “returns data when fake returns data”.

## Execution Steps

1. Diff feature vs existing tests; list **uncovered** failure modes and invariants.
2. Write adversarial cases that would catch those gaps **first**.
3. Use controllable fakes (flags, delayed futures / Completers) so races are deterministic.
4. Run tests. On red: classify product vs harness (table above) and fix the right layer.
5. Re-run until green **without** dropping invariants; broaden if a fix opens a new gap.

## Output Contract

- [ ] ≥1 adversarial/edge case per non-trivial behavior (not only success)
- [ ] Explicit hunt for flows missing from prior tests / code paths
- [ ] Explicit “must not” asserts where data loss or auth bleed is possible
- [ ] Any real bug found → production/UI fix landed with the test
- [ ] No real network; fakes at repo/provider boundary
- [ ] `fvm flutter test` on changed files passes

## References

- [references/adversarial-checklist.md](references/adversarial-checklist.md) — attacks to try
- Sibling: [flutter-bloc](../flutter-bloc/SKILL.md) for Freezed Bloc layout under test
