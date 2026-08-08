---
name: flutter-testing
description: "Trigger: test, flutter test, unit test, widget test, edge case, adversarial, cobertura. Write aggressive paga-aqui tests — edge/adversarial first, not happy-path-only."
---

# Flutter testing — adversarial (paga-aqui)

Tests must **attack** the code. A green happy path alone is a failed test suite.

## Activation Contract

Apply when writing, extending, or reviewing any test under `test/`, or when a feature/PR claims “tests added”.

## Hard Rules

- **Happy path is not enough.** Every behavior needs at least one success case **and** failure / empty / race / invariant cases that matter.
- Prefer **behavior + invariants** over mirroring implementation line-by-line.
- Fake/stub at repository or provider boundaries; do not hit real Supabase/network in unit tests.
- Name tests by **scenario risk** (`keeps cache on sync failure`), not by method name alone.
- Assert **what must not happen** (cleared cache, resurrected user, double emit wipe, snack on auth sync, etc.).
- Cover concurrency when the code has it: overlapping events, sign-out mid-request, load vs refresh guards.
- Run with `fvm flutter test <path>`; fix flakes (stream races) instead of weakening asserts.
- Absolute imports: `package:paga_aqui/...`.

## Decision Gates

| Target | Minimum aggressive coverage |
| --- | --- |
| Bloc/Cubit handler | Success + failure + empty; auth/user cleared mid-flight if applicable |
| Local cache / sync | Stale-on-failure; per-user key isolation; no wipe on error |
| Repository cloud-first write | Cloud fail → local unchanged; success → local updated |
| Widget / dialog | Loading, error snack, disabled-while-busy, signed-out gate |
| Pure helper / framing | Boundary values + invalid / out-of-range inputs |
| Platform channel codec | Encode + decode round-trip; null/malformed payload if realistic |

Reject the suite if it only asserts “returns data when fake returns data”.

## Execution Steps

1. List **failure modes** and invariants from the feature (offline, empty, auth flip, concurrent taps, stale UI).
2. Write adversarial cases first; add one thin happy path last if not already implied.
3. Use controllable fakes (flags, delayed futures) so races are deterministic.
4. Assert state fields that encode the invariant (`ids` preserved, `refresh.isError`, list non-empty).
5. Run the narrow test file; then related feature tests if touch shared fakes/DI.

## Output Contract

- [ ] ≥1 adversarial/edge case per non-trivial behavior (not only success)
- [ ] Explicit “must not” asserts where data loss or auth bleed is possible
- [ ] No real network; fakes at repo/provider boundary
- [ ] `fvm flutter test` on changed files passes

## References

- [references/adversarial-checklist.md](references/adversarial-checklist.md) — catalog of attacks to try
- Sibling: [flutter-bloc](../flutter-bloc/SKILL.md) for Freezed Bloc layout under test
