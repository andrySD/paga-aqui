---
name: flutter-bloc
description: "Trigger: setState, Bloc, Cubit, Freezed, estado, flutter_bloc, build_runner. paga-aqui state = Bloc/Cubit + Freezed; no setState unless user asks."
---

# Flutter BLoC + Freezed (paga-aqui)

Prefer **Bloc + Freezed events/state**; Cubit only for tiny emit-only UI helpers.

## Activation Contract

Apply when writing/changing Flutter UI state: screens, forms, map controls, loading/error, feature logic.

## Hard Rules

- Do **not** use `setState` unless the user explicitly asks.
- Events and states are **`@freezed`**. No Equatable / hand-rolled `==` / plain `copyWith`.
- **No logic in the UI** — filtering, validation, derived data live in Bloc/Cubit; widgets only forward input and render state.
- Wire with `BlocProvider` / `BlocBuilder` / `BlocListener` / `BlocConsumer` / `BlocSelector` (`buildWhen` / `listenWhen`). Side effects in `BlocListener`, not `build`.
- Feature folder: `lib/features/<feature>/bloc/` (component-scoped blocs under `.../components/<name>/bloc/`).
- Event/state files are **`part of`** the main bloc/cubit file — never standalone libraries.
- Absolute imports: `package:paga_aqui/...`.
- After Freezed edits: `fvm dart run build_runner build --delete-conflicting-outputs` (commit `*.freezed.dart`).
- `fromJson` / `.g.dart` only when the model/state is serialized; in-memory UI state needs Freezed only.

## Naming & file layout

| Role | File | Type |
| --- | --- | --- |
| Bloc | `{feature}_bloc.dart` | `XxxBloc` |
| Events | `{feature}_event.dart` | `part of` → `XxxEvent` union |
| State | `{feature}_state.dart` | `part of` → `XxxState` |
| Generated | `{feature}_bloc.freezed.dart` | from main file |
| Cubit | `{name}_cubit.dart` | `XxxCubit` |
| Cubit state | `{name}_state.dart` | `part of` cubit |
| Cubit generated | `{name}_cubit.freezed.dart` | |

Main file parts (order):

```dart
part 'feature_bloc.freezed.dart';
part 'feature_event.dart';
part 'feature_state.dart';
```

Event factories: camelCase (`started`, `retryPressed`). Private impls: `_FeatureEventRetryPressed`. Register handlers with `on<_FeatureEventRetryPressed>(...)`.

State: single data class + `@Default` + `copyWith`, or sealed union (`.initial` / `.loading` / …). Optional `const XxxState._();` for custom getters.

## Decision Gates

| Situation | Action |
| --- | --- |
| New screen / feature flow | **Bloc** + Freezed events + state |
| Tiny filter/search/measure helper | **Cubit** + Freezed state |
| Static widget | No bloc |
| User asked for setState | Only for that request |

## Execution Steps

1. Create `bloc/` under the feature with the four files above (or cubit trio).
2. Model Freezed event/state; implement handlers; no Flutter UI imports in bloc.
3. Provide at screen/dialog boundary (`BlocProvider` / `BlocProvider.value` from `initState` if needed).
4. Run build_runner; keep generated files in sync.
5. UI: `BlocBuilder`/`Selector` for rebuilds; `BlocListener` for nav/snackbars.

## Output Contract

- No `setState` for app state.
- New interactive features use Freezed Bloc (or justified Cubit) with the part-file layout above.
- Generated Freezed output present after changes.

## Minimal shapes

**Bloc (preferred):**

```dart
// feature_bloc.dart
part 'feature_bloc.freezed.dart';
part 'feature_event.dart';
part 'feature_state.dart';

class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  FeatureBloc() : super(const FeatureState()) {
    on<_FeatureEventRetryPressed>(_onRetryPressed);
  }
}
```

```dart
// feature_event.dart
part of 'feature_bloc.dart';

@freezed
class FeatureEvent with _$FeatureEvent {
  const factory FeatureEvent.retryPressed() = _FeatureEventRetryPressed;
}
```

```dart
// feature_state.dart
part of 'feature_bloc.dart';

@freezed
abstract class FeatureState with _$FeatureState {
  const factory FeatureState({
    @Default(false) bool tileError,
  }) = _FeatureState;
}
```

**Cubit (helper only):** same part pattern; state Freezed; methods call `emit(state.copyWith(...))`.
