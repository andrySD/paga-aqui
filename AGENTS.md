# Agent notes — Paga Aquí

Agent skills live in [`.agents/skills/`](.agents/skills/) (tool-agnostic). When writing Flutter UI or features, follow these first:

| Skill | Rule |
| --- | --- |
| [flutter-conventions](.agents/skills/flutter-conventions/SKILL.md) | Umbrella — read before UI work |
| [flutter-bloc](.agents/skills/flutter-bloc/SKILL.md) | Bloc + Freezed; no `setState` unless asked |
| [flutter-l10n](.agents/skills/flutter-l10n/SKILL.md) | `context.l10n.*`; locales es + en only |
| [flutter-theme-colors](.agents/skills/flutter-theme-colors/SKILL.md) | `context.colorScheme.*`; no hardcoded colors |
| [flutter-testing](.agents/skills/flutter-testing/SKILL.md) | Tests: adversarial / edge cases required; happy path alone is insufficient |

Product: Cuba transfer-acceptance map. Stack: Flutter + Supabase (planned).
