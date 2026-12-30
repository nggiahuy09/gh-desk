# State Management Guide

## Overview

State is managed with BLoC via `flutter_bloc`. This file owns bloc structure, state wiring and UI integration; naming, ordering and constraints are in `CLAUDE.md`. Every bloc error is logged by `GDBlocObserver` (`lib/base/logging/`).

## Quick Reference

- Events: `{Noun}{Verb}Event`; internal events start with `_`.
- States: `final`, `@immutable`, `with Equatable`.
- Dispatch with `context.read<XBloc>().add(...)` only from one-shot callbacks.
- After an `await`, use `maybeAdd()` (from `lib/base/extensions/bloc_extension.dart`, created with the first bloc); sync handlers may use `add()`.
- Streams: subscribe with `emit.forEach` / `emit.onEach`, never a manual `StreamSubscription` field.
- Collections in state: unmodifiable getters.

## File Wiring

```
{feature}/presentation/blocs/
├── {feature}_bloc.dart    # imports + part directives + bloc
├── {feature}_event.dart   # part of '{feature}_bloc.dart'
└── {feature}_state.dart   # part of '{feature}_bloc.dart'
```

- Event and state files are `part of` the bloc file; all imports live in the bloc file; consumers import only the bloc file.
- Events and states have a `sealed` base class; the bloc is `Bloc<XEvent, XState>`, never `Bloc<Object, …>`.
- A Cubit is fine for UI-only state with no events worth naming (a toggle, a selected tab). Anything that calls a use case is a Bloc.

## Events

- `final class`, `@immutable`, no Equatable.
- Carry individual validated fields, not use-case input objects; the handler builds the input.
- Bloc-internal events are private: `_InitializeEvent`, `_BatteryChangedEvent`.

## States

> **Agent — ask before implementing a new bloc:** "Which state pattern? 1. **Reconstruction** (default): several `final` subclasses, each one a transition, no `_copyWith`. 2. **Single-state**: one class with a private `_copyWith`, only for a complex, field-heavy form." Skip the question when the user named a pattern or the answer is obvious (a simple load/display bloc → Reconstruction). Then apply every fitting practice below without asking.

States are `final`, `@immutable`, `with Equatable`; subclasses override `props` as `[...super.props, …]`.

### Reconstruction (default)

- Many states, built by construction. `_copyWith` is forbidden in this pattern.
- Naming: `{Feature}InitState`, `{Feature}LoadingState` (prefix the action when several actions load: `{Feature}RefreshLoadingState`), `{Feature}ChangedState`, `{Feature}LoadSuccessState`/`{Feature}LoadedState`, `{Feature}LoadErrorState`, or a specific name (`ReminderCreatedState`).

### Single-state (complex forms only)

One immutable state with all screen data, a `phase` field (enum when flag-like, sealed class when a phase carries data), nullable async fields, a private `_copyWith`, and a named `initial` constructor. Add bool getters (`bool get isSaving`) so the UI never writes `state.phase is X`. Prefer `BlocSelector` for slices.

## Dependency Resolution

Blocs build their use cases at field declaration from the abstract repository; the constructor only takes UI/config inputs (ids, flags).

```dart
final class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(const WeatherInitState()) {
    on<_InitializeEvent>(_initializeEventHandler);
    add(const _InitializeEvent());
  }

  final _getCurrentWeather = GetCurrentWeatherUseCase(getIt.get<WeatherRepository>());
}
```

## Using Blocs in UI

- `BlocProvider` near the subtree that owns the bloc (in the page).
- `BlocBuilder` for rebuilds, `BlocListener` for side effects, `BlocConsumer` for both, `BlocSelector` for a slice.
- Wrap only the widgets that change; the clock panel must not rebuild the weather panel.
- `buildWhen`/`listenWhen` use `(prev, next)` or `(_, next)`.
- In builder callbacks, name the builder context `_` and dispatch with the outer `build` context.
- Exhaustive `switch` over sealed states instead of `if (state is …)` chains.

## Practices (apply every one that fits)

| Practice              | Apply when                                                       |
| --------------------- | ---------------------------------------------------------------- |
| Stream subscription   | Data arrives as a stream (battery, notifications, BLE, settings) |
| Persistent-props      | 2+ states share non-nullable fields                              |
| Debounce              | Text input drives a query                                        |
| Navigation state      | The bloc decides when to route                                   |
| Typed error hierarchy | 2+ structurally different error categories                       |
| Intermediate grouping | `buildWhen`/`listenWhen` matches 3+ state types                  |
| Initialized static UI | The whole page needs a non-nullable async-loaded session         |
| Selection transition  | A selection is separate from whether a later action may run      |
| Validating reset      | Repeated submit can emit identical error states                  |

### Stream subscription

The bloc owns the subscription through the emitter, so it is cancelled when the handler or bloc closes.

```dart
Future<void> _watchEventHandler(_WatchEvent event, Emitter<BatteryState> emit) {
  return emit.forEach(
    _watchBattery.execute(),
    onData: (result) => result.fold((_) => const BatteryUnavailableState(), BatteryChangedState.new),
  );
}
```

- Register the watch handler with a restartable transformer when the stream depends on event input, so a new event cancels the old stream.
- A stream that never errors still maps `Left` values to an error state; never let a stream error reach the zone.

### Persistent-props

When 2+ states share non-nullable fields, the sealed base carries them; each subclass still names the transition. Not for a field only one subclass needs.

```dart
sealed class ReminderListState with Equatable {
  const ReminderListState({required List<ReminderEntity> reminders}) : _reminders = reminders;

  final List<ReminderEntity> _reminders;

  List<ReminderEntity> get reminders => List.unmodifiable(_reminders);

  @override
  List<Object?> get props => [_reminders];
}
```

### Debounce

Use a debounce transformer on the text-change event (300 ms, distinct). There is no transformer package yet: ask before adding `bloc_concurrency`, `stream_transform` or `rxdart`, then put the helpers in `lib/src/shared/helpers/bloc/`.

### Navigation state

Never call `context.go` or hold a navigator in a bloc. Emit a dedicated state (`ReminderSavedNavigateBackState`) and route from a `BlocListener` with `listenWhen: (_, next) => next is …`.

### Typed error hierarchy

A sealed intermediate error state declares `String getMessage()` (or `getMessage(locale)` once localization exists); each concrete error implements it, so the UI never switches on error types.

### Intermediate grouping

When a condition lists 3+ state types of one category, add a sealed intermediate class (`sealed class PcLinkErrorState extends PcLinkState`) and match that instead.

### Initialized static UI

When the page needs a non-nullable session loaded asynchronously, only `{Feature}InitializedState` carries it; the bloc self-starts with `maybeAdd(const _InitializeEvent())`; the view shows a placeholder until `state is {Feature}InitializedState`.

### Selection transition

Apply a selection and emit a changed state; return early only when the value is unchanged. Conditions that block a later action (save, connect) belong to that action's handler, which emits an explicit validation error.

### Validating reset

When the user can repeat an action that produces an identical error state, emit a transient `{Feature}ValidatingState` first so `BlocListener` sees the error again. Not needed when a loading state already comes in between.

## Must Avoid

1. `add()` after an `await` → use `maybeAdd()`.
2. Adding events in `build()` → use the bloc constructor or `initState`.
3. Non-exhaustive state handling → exhaustive `switch`.
4. Casting or type-checking `state` in a handler to read subclass data → pass it in the event.
5. Storing `GDException` in a state → map it to a message or a view-ready error entity in the handler.
6. A manual `StreamSubscription` field in a bloc → `emit.forEach`.
7. `asyncMap` straight on a watched repository stream → `.unpaused.asyncMap(…)`; sources here read again on every resume, so a failing one loops.
