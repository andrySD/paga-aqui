# Adversarial checklist (paga-aqui)

Use this when inventing cases. Pick every row that applies; skip only if truly impossible.

## Auth / session

- [ ] `userId` null / empty clears state and does not resurrect after in-flight sync
- [ ] Switch user A → B does not show A’s cached IDs
- [ ] Signed-out UI path: no crash on refresh/toggle

## Sync / cache

- [ ] Remote error keeps previous local list (stale-but-present)
- [ ] Empty remote result becomes empty local (distinguish from error)
- [ ] Manual refresh vs auth sync: snacks / loading flags do not leak across
- [ ] Concurrent `load` + `refresh`: second call no-ops or queues safely
- [ ] Cache key includes `userId` (`favorite_place_ids_<userId>` pattern)

## Mutations (add/remove/update/hide)

- [ ] Cloud failure leaves local unchanged
- [ ] Success updates local and derived lists
- [ ] Double-tap while loading is ignored
- [ ] Hidden / missing place IDs skipped when resolving from places cache

## Streams / timing

- [ ] External `PlacesChange` refreshes derived favorites without wiping IDs
- [ ] Wait for loading→settled before asserting post-auth actions (avoid hydrate race)
- [ ] Controllable delay in fake to force mid-flight sign-out

## UI / widgets

- [ ] Error snack on failure; success snack only on user-initiated refresh
- [ ] Control disabled or non-interactive while busy
- [ ] Empty state vs loading spinner (loading + empty list only)

## Anti-patterns (do not ship)

- Only `expect(result.isData)` when fake always succeeds
- Asserting private method call counts with no user-visible invariant
- Ignoring flakes by deleting the race assertion
- Changing the test to match a buggy product (hide the bug instead of fixing code/UI)
- Covering only paths already exercised by existing tests (no hunt for gaps)
