---
name: flutter-theme-colors
description: "Trigger: Color(0x, Colors., colorScheme, tema, theme, colores, ThemeExtension. No hardcoded colors; define in ColorScheme extension file; access via context.colorScheme.miColor."
---

# Flutter theme colors (paga-aqui)

## Activation Contract

Apply when styling Flutter UI: backgrounds, text colors, icons, banners, FABs, borders, maps chrome — any `Color` usage in widgets.

## Hard Rules

- Do **not** put manual colors in widgets (`Color(0xFF...)`, `Colors.red`, `ColoredBox(color: Color(...))`, inline hex).
- Put app colors in a **ColorScheme / ThemeExtension file** (new dedicated file under `lib/core/theme/`).
- Access custom colors with **`context.colorScheme.miColor`** (BuildContext extension → theme extension).
- Register the extension on `ThemeData.extensions` (light and dark when both exist).
- Prefer semantic names (`mapLoadingBackground`, `tileErrorContainer`, `onTileError`) over raw hue names (`lightBlue2`).
- Material roles that already exist on Flutter's `ColorScheme` (primary, error, surface, …) may use `Theme.of(context).colorScheme.primary` **or** be mirrored on the app extension for a single access style — prefer **one** style: `context.colorScheme.*` for app UI.

## Decision Gates

| Situation | Action |
| --- | --- |
| Need a new brand/UI color | Add field on theme extension + light/dark values; use `context.colorScheme.x` |
| One-off opacity of existing color | `context.colorScheme.x.withValues(alpha: …)` OK |
| Third-party map tile pixels | N/A (tiles are images) |
| User asks for a hard-coded color temporarily | Still add to extension unless they insist |

## Execution Steps

1. Create/update `lib/core/theme/app_color_scheme.dart` as `ThemeExtension<AppColorScheme>` with `copyWith` + `lerp`.
2. Expose:

```dart
// In lib/extensions/build_context_extension.dart
extension BuildContextX on BuildContext {
  AppColorScheme get colorScheme =>
      Theme.of(this).extension<AppColorScheme>()!;
}
```

3. Attach on `MaterialApp.theme` / `darkTheme`: `extensions: [AppColorScheme.light]` (and `.dark`).
4. In widgets: `color: context.colorScheme.miColor` — never literals.

## Output Contract

- No new hardcoded UI colors in feature widgets.
- New colors live in the theme extension file and are read via `context.colorScheme.*`.

## Note on naming

User-facing rule spelling is `context.colorScheme` (not `colorSheme`). The type may be `AppColorScheme` to avoid clashing with Flutter's `ColorScheme` class.
