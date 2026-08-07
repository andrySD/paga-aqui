---
name: flutter-l10n
description: "Trigger: l10n, i18n, localizacion, AppLocalizations, context.l10n, texto UI, strings, espanol, ingles. All user-facing strings via gen-l10n; access with context.l10n; locales es and en only for now."
---

# Flutter l10n (paga-aqui)

## Activation Contract

Apply when adding or changing any user-visible text: labels, buttons, errors, tooltips, titles, semantics.

## Hard Rules

- No hardcoded UI strings in Dart widgets (`'Reintentar'`, `"OpenStreetMap"` UI copy, etc.). Attribution required by a third party may stay as the legal proper name if it is not product UI copy — prefer l10n when in doubt.
- Use Flutter **gen-l10n** (`flutter: generate: true`, ARB templates).
- Locales **for now**: `es` (default) and `en` only. Do not add other locales unless asked.
- Access strings with **`context.l10n.miLabel`** via a `BuildContext` extension (not `AppLocalizations.of(context)!` scattered everywhere).
- Every new key must exist in **both** `app_es.arb` and `app_en.arb`.
- Key names: lowerCamelCase, descriptive (`mapTileLoadError`, `zoomInTooltip`).

## Decision Gates

| Situation | Action |
| --- | --- |
| New button/label/error | Add ARB keys es+en, use `context.l10n.*` |
| String with placeholder | ARB placeholder + `context.l10n.foo(arg)` |
| Debug/log message | Plain English string OK (not l10n) |
| New language requested | Only after user asks |

## Execution Steps

1. If l10n is not wired yet: enable `generate: true`, add `l10n.yaml`, ARBs, `localizationsDelegates` + `supportedLocales` on `MaterialApp`, and:

```dart
// In lib/extensions/build_context_extension.dart
extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
```

2. Add keys to template ARB and the other locale.
3. Run code generation (`flutter gen-l10n` / `flutter pub get`).
4. Replace widget text with `context.l10n.miLabel`.

## Output Contract

- UI copy goes through `context.l10n.*`.
- es + en stay in sync for every new key.

## Expected paths

```
lib/l10n/app_en.arb
lib/l10n/app_es.arb
l10n.yaml
lib/extensions/build_context_extension.dart   # context.l10n, localizeError, …
```
