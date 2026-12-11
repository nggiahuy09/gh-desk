## Core Philosophy

- **Will this become a headache 3 months from now?** Keep the implementation easy to maintain, so later changes are seamless and hard to get wrong.
- **How easy is this to break?** Cover edge and corner cases: data eligibility, error states, empty states, permission denied, the phone being offline or the PC link dropping.
- **No guessing, no assumption.** Do not infer what a class, function or parameter does from its name; read it and trace its usage end to end. Something being in context does not make it correct or current.
- **True work, no workaround.** Solve the root cause. No half-baked code that only passes static analysis. Discuss with the user when unsure.
- **Never be too confident.** Back answers with evidence: code, test output, logs.
- **Follow rules strictly.** Do not circumvent a constraint with tricks, `// ignore:` or lint changes to avoid review.

## Documentation Guide — MANDATORY

**Read the matching `.ai/rules/` file(s) BEFORE writing any code.** Read them fresh each task; do not rely on memory.

| File                            | Read BEFORE                                                                           |
| ------------------------------- | ------------------------------------------------------------------------------------- |
| `.ai/rules/CONTEXT.md`          | Starting a task, understanding the tech stack, evaluating libraries                   |
| `.ai/rules/ARCHITECTURE.md`     | Creating any new file, designing modules, data flow, layer decisions, DI registration |
| `.ai/rules/STATE_MANAGEMENT.md` | Creating blocs, wiring UI with state, debugging state issues                          |
| `.ai/rules/WIDGET_GUIDE.md`     | Building UI, data shaping before rendering                                            |
| `.ai/rules/LOGGING.md`          | Adding logs, auditing error paths, deciding what/where to log                         |
| `.ai/rules/LOCALIZATION.md`     | Adding or changing user-facing text, showing dates, numbers or durations              |
| `.ai/rules/CACHING.md`          | Caching an API response, reading `GDCacheStore`, showing stale data offline           |
| `.ai/rules/API_GUIDE.md`        | Calling an HTTP API, writing a remote datasource or its models, mapping API failures  |
| `CLAUDE.md`                     | **(This file)** Workflow, code conventions, naming, ordering, validation              |

Minimum reads per task type:

- New feature end to end: `ARCHITECTURE.md` + `STATE_MANAGEMENT.md` + `WIDGET_GUIDE.md`
- New bloc/use case/repo: `ARCHITECTURE.md` + `STATE_MANAGEMENT.md`
- UI-only change: `WIDGET_GUIDE.md` + `STATE_MANAGEMENT.md` (+ `LOCALIZATION.md` when it adds or changes text)
- Logging or error paths: `LOGGING.md` + `ARCHITECTURE.md`

## Workflow

- Work is split into tasks `GHD-xxx`. One task = one PR = one goal, 5–13 files (cap 15) including tests, excluding generated files (Drift, Pigeon, `pubspec.lock`). Over 15 → split into `GHD-xxxa`, `GHD-xxxb`.
- Branch `task/GHD-xxx` from the latest `main`; PR title starts with the task ID.
- Every Dart/Flutter command goes through FVM: `fvm flutter …`, `fvm dart …`.
- **Ask before adding any package** (dependency or dev_dependency), naming the package and why.
- In `pubspec.yaml`, every package (SDK ones included) has a one-line comment above it saying what it does, plus any version-pin reason; one blank line between packages.
- Public repository: never commit keys, tokens, pairing keys, real notification content or real logs.

## Naming Conventions

| Component      | Pattern                 | Example                       |
| -------------- | ----------------------- | ----------------------------- |
| Bloc           | `{feature}_bloc.dart`   | `weather_bloc.dart`           |
| Event          | `{feature}_event.dart`  | `weather_event.dart`          |
| State          | `{feature}_state.dart`  | `weather_state.dart`          |
| Widget         | `{name}_widget.dart`    | `weather_panel_widget.dart`   |
| Page           | `{name}_page.dart`      | `home_page.dart`              |
| UseCase        | `{name}_uc.dart`        | `get_current_weather_uc.dart` |
| Repo Interface | `{name}_repo.dart`      | `weather_repo.dart`           |
| Repo Impl      | `{name}_repo_impl.dart` | `weather_repo_impl.dart`      |
| Datasource     | `{name}_datasrc.dart`   | `weather_remote_datasrc.dart` |
| Extension      | `{type}_extension.dart` | `date_time_extension.dart`    |
| API resource   | `{name}_resource.dart`  | `forecast_resource.dart`      |
| Model          | `{name}_model.dart`     | `forecast_model.dart`         |

### Class Naming

- `GD` prefix for base/shared classes: `GDUseCase`, `GDException`, `GDLogging`, `GDRoutes`.
- PascalCase for classes, camelCase for methods/variables, snake_case for file names.

### Class Modifiers

- Concrete pages, views, widgets, `State<T>` subclasses and blocs are `final class`, private ones included.
- Do NOT use `final` on a class meant to be extended:
  - Shared parent of several widgets → `abstract base class`, each concrete child `final class`.
  - Concrete class that must also be extendable → `base class`.
  - Bloc event/state hierarchies → `sealed` base with `final` subclasses (see `STATE_MANAGEMENT.md`).
  - Repository/service contracts implemented elsewhere → `abstract class` or `abstract interface class`, never `final`.
- Do not make a class `final` if tests fake it through `implements`/`extends` from another library.

## Code Style

### Formatting

- Max line length 180 (`formatter.page_width` in `analysis_options.yaml`).
- Prefer `const`. Rounded doubles keep `.0` (`12.0`, not `12`).
- Inline single-use intermediate variables, unless they shorten a long line or name a complex expression (ternaries, `where`/`map` chains).
- Invoke callbacks with `.call()` (`onTap.call()`, `onChanged.call(value)`). Exceptions: `emit()` in blocs, `.execute()` on use cases, and passing a callback straight to a widget (`InkWell(onTap: onCancel)`).

### Imports

- Inside `lib/`, project files are imported with **relative** paths (`prefer_relative_imports`). Tests import `lib/` through `package:gh_deck/…`.
- Order: `dart:` → `package:` → blank line → relative; alphabetical within each group.
- Prefer a barrel file when one exists (e.g. `lib/base/domain/domain.dart` once added). A file exported by a barrel must not import that barrel.

### Comments

- As few as possible, each short (usually one line). Only for:
  - a class or variable whose name alone does not say what it is;
  - "magic" logic: complex or multi-step flows (use cases, bloc event handling, non-obvious framework behaviour).
- No doc comments that restate the name or the code, no roadmap notes ("comes in GHD-xxx"), no paragraphs.

### Encapsulation

- No mutable public fields; use private fields with getters or named mutation methods.
- Callbacks wired by external code go through the constructor as final private fields.
- Entities and bloc states expose collections as unmodifiable getters (not widgets).

### Entity Classes

- Do not construct entities inside widgets. Entities never import data-layer models or generated types.
- Prefix an ambiguous child entity with its feature: `WeatherLocationEntity`, `PcLinkDeviceEntity`.

### UseCase Pattern

- Input classes are plain immutable classes, not `Equatable`, not records.
- The input class lives at the end of the use-case file unless a repository reuses it.

### Null Safety

- Use `?.` instead of checking `!= null` before a call.
- Avoid chaining `!` and `?`; bind to a final local and null-check it.

### Types

- Never declare `dynamic`: not on fields, parameters, return types, locals, type arguments (`List<dynamic>`, `Map<String, dynamic>`) or casts (`as dynamic`). Use the real type; for a value of unknown shape use `Object?` and narrow it with `is` or a pattern. The `avoid_annotating_with_dynamic` lint only catches parameters; review the rest.
- Untyped data (`jsonDecode`, platform channel, BLE payload, settings JSON) gets its type where it enters, in the datasource or model: `fromJson(Map<String, Object?> json)` or a decoder function. Nothing untyped reaches a repository.
- JSON lists and maps decode as `List<dynamic>` / `Map<String, dynamic>`, so `as List<String>` throws at runtime. Build a typed copy (`List<String>.from(json as List<Object?>)`) instead of casting the collection.
- Only exception: a signature you must match, such as an override of a package API (`BlocObserver.onError(BlocBase<dynamic> bloc, …)`) or generated code. Do not let that `dynamic` spread past the override.

### Parameters

- Named parameters only for > 3 parameters, or when two or more share a type. Never named for a single parameter.
- Widgets, views, pages and blocs always use named parameters.
- No generic names (`value1`, `value2` → `primaryValue`, `secondaryValue`).

## Field/Parameter Ordering

Group by type in this order, sorted by name within each group:

1. Collections (List, Map, Set)
2. UI types (Widgets, Controllers, FocusNode, Services)
3. User-defined classes (Entity, Bloc)
4. Enums
5. Complex Dart types (DateTime, Stream, Duration…)
6. Primitives: String > double > int > bool
7. Callbacks: avoid `VoidCallback`/`ValueChanged<T>`; order `void Function()` → `void Function(T)` → `void Function(T1, T2)` → `T Function()` → `T Function(T)`

Constructor parameters follow declaration order; call sites follow the constructor's order; super fields come first.

## Class Member Ordering

1. Constructors (default first)
2. Constants of the same type
3. Static methods returning the same type
4. Final fields from the constructor
5. Other static methods
6. Static properties/constants
7. Mutable properties (getter → private field → setter, no blank lines)
8. Read-only properties (except `hashCode`)
9. Overridden getters/setters/methods
10. Operators (except `==`)
11. Methods (except `toString`, `build`)
12. `build`
13. `operator ==`, `hashCode`, `toString`, diagnostics

## Enums

- camelCase values; declared at the end of the file that owns them, or in `domain/entities/{feature}_{name}_enum.dart` when several files use them.
- Compile-time constant properties (colors, icons, keys) are constructor fields on the enum, positional unless > 3 or optional. Never re-derive them with a `switch` in a widget.
- Enums fed from outside (platform channel, BLE message, API) end with an `unknown` value, parsed by `static X fromRemote(String? value)` with a `_ => X.unknown` branch; serialize with an exhaustive `toRemote()` switch.
- Derived booleans are getters: `bool get isCharging => this == BatteryStatus.charging;`.
- Member order: values → const constructor → fields → static parsers → derived getters → other methods.
- A domain enum may import constants but never the data layer, widgets or blocs.

## Constraints

Do not circumvent these with tricks. If a task cannot be done within them, stop and raise it as a blocker.

- **Blocs never call repositories directly.** All repository access goes through a use case. Blocs resolve the abstract repository (`getIt.get<WeatherRepository>()`) only to build use cases at field declaration.
- **No cross-calling within a layer.** Use cases do not call use cases; repositories do not call repositories. Use cases call repositories; repositories call datasources.
- **No `context.read()` in `build()` or `builder:` callbacks.** Use `BlocBuilder`, `BlocSelector` or `context.select`. `context.read` only in one-shot callbacks (`onTap`, `BlocProvider.create`, lifecycle methods). After an `await`, check `context.mounted` first.
- **`maybeAdd()` after async work**, never `add()`: the bloc may be closed by then. Sync handlers may use `add()`.
- **No runtime type checks or casts on state inside blocs.** Pass needed data through the event payload.
- **`getIt.get<>()` always names the abstract type**, never the implementation.
- **No local functions** (functions defined inside functions).
- **No functions returning widgets**; write a private widget class.

## Analysis

- `fvm dart format` on changed files; `fvm flutter analyze` on the whole project, fixing errors first.
- `fvm flutter test` must pass; logic gets unit tests, UI gets a golden test or a screenshot from the OnePlus Ace 3 in the PR.
- Do not hand-edit generated files (`*.g.dart`, Drift, Pigeon); regenerate them.
