---
name: flutter-conventions
description: "Trigger: Flutter UI, pantalla, feature, widget, MapPage, refactor UI. paga-aqui Flutter conventions: BLoC (no setState), l10n via context.l10n, colors via context.colorScheme. Read sibling skills before coding UI."
---

# Flutter conventions (paga-aqui)

## Activation Contract

Apply on **any** Flutter UI or feature work in this repo before writing widgets.

## Hard Rules

1. **State**: Bloc + Freezed (project layout). Cubit only for tiny helpers. No `setState` unless asked. → [flutter-bloc](../flutter-bloc/SKILL.md)
2. **Text**: Internationalized. Locales **es** + **en** only for now. Use `context.l10n.miLabel`. → [flutter-l10n](../flutter-l10n/SKILL.md)
3. **Colors**: No manual colors. Define in the ColorScheme theme-extension file. Use `context.colorScheme.miColor`. → [flutter-theme-colors](../flutter-theme-colors/SKILL.md)
4. **Tests**: Adversarial / edge cases required; happy path alone is insufficient. → [flutter-testing](../flutter-testing/SKILL.md)

If infrastructure (l10n, theme extension, `flutter_bloc`, `freezed`/`build_runner`) is missing, **add it** as part of the task rather than bypassing these rules.

## Decision Gates

| Need | Skill to follow |
| --- | --- |
| Loading flags, errors, map/UI state | flutter-bloc |
| Labels, errors, tooltips, buttons | flutter-l10n |
| Any Color / theme styling | flutter-theme-colors |
| Unit / widget / bloc tests | flutter-testing |
| New screen from scratch | All four (bloc, l10n, colors, testing) |

## Execution Steps

1. Read the three sibling skills linked above.
2. Ensure deps/extensions exist (`flutter_bloc`, `freezed`, `build_runner`, gen-l10n, `AppColorScheme` + context extensions).
3. Implement the feature complying with all three.
4. Self-check: no `setState`, Freezed parts for bloc state/events, no raw UI strings, no color literals.

## Output Contract

New/changed UI must satisfy:

- [ ] Freezed Bloc/Cubit (project file layout) + `BlocBuilder`/`Listener`
- [ ] Strings via `context.l10n.*` (es + en ARB keys)
- [ ] Colors via `context.colorScheme.*`
- [ ] Tests include adversarial/edge cases (not happy path only) → [flutter-testing](../flutter-testing/SKILL.md)
