# Localization Guide

## Scope

GH Deck ships in English and Vietnamese. This file owns where strings live, how keys are named, how to translate, and how dates and numbers are shown. Widget rules are in `WIDGET_GUIDE.md`; naming, ordering and validation in `CLAUDE.md`.

## Quick Reference

- Every user-facing string lives in `lib/l10n/app_en.arb` and `lib/l10n/app_vi.arb`, added to both in the same change. No string literal shown to the user in a widget.
- Read strings with `context.gdStrings.<key>` (`lib/l10n/gd_strings.dart`), once per `build`: `final strings = context.gdStrings;`.
- English is the source of truth; Vietnamese reads naturally, not word for word.
- Dates, numbers and durations go through `context.gdFormats` (`lib/l10n/gd_formatters.dart`), never string concatenation or `toString()`.
- After editing an ARB file: `fvm flutter gen-l10n`. The output in `lib/l10n/gen/` is committed; CI fails when it is stale.

## Structure

- `l10n.yaml`: gen-l10n settings. Output class `GDLocalizations`, never-null getter, `required-resource-attributes` (every key needs a description).
- `lib/l10n/app_en.arb`: the template. Each key has an `@key` entry with a `description` for translators and `placeholders` when it has any.
- `lib/l10n/app_vi.arb`: the same keys, values only (no `@key` entries).
- `lib/l10n/gen/`: generated `GDLocalizations`; never edit by hand.
- `lib/l10n/gd_strings.dart`: the `context.gdStrings` accessor; it also re-exports `GDLocalizations`, so import this file, not `gen/`.
- `lib/l10n/gd_formatters.dart`: `GDFormatters` and the `context.gdFormats` accessor (see Formats).
- The app follows the phone language: vi when the phone prefers Vietnamese, otherwise en. Settings › Display can override it with System / EN / VI, stored as `en` or `vi` under `app.locale` in the `settings` table (System removes the key).
- `AppLocaleBloc` (`lib/src/shared/locale/`) is provided above `MaterialApp` and sets its `locale`, so a change applies at once. Until the first read the app shows the phone language, so a stored override can flash in a frame later.

## Key Naming

- lowerCamelCase, prefixed by the feature or screen that owns it: `homeGreeting`, `settingsDisplayLanguage`, `reminderSnoozeAction`, `weatherStaleLabel`. App-wide copy starts with `app`.
- Name the purpose, not the words: `waterGoalReachedBody`, not `greatJob`. No bare `title`, `label`, `ok`.
- Suffixes: `…Title` / `…Body` for a heading and its text, `…Action` for a button, `…Label` for a tile or field label, `…Hint` for placeholder text, `…Error` for an error message.
- A key is used by one screen. Two screens that happen to share words still get two keys, so one can change without the other.
- Keys are grouped by feature in the ARB file, in the same order in both files.

## Placeholders And Plurals

- Typed placeholders in the `@key` entry: `{"placeholders": {"count": {"type": "int"}}}`. Use `String` only for text the app already formatted (a formatted date or number).
- Never build a sentence from pieces in Dart (`'$count ' + strings.minutes`): word order differs between en and vi. Put the whole sentence in one message with placeholders.
- Counts use ICU plurals: `"{count, plural, =0{No reminders} =1{1 reminder} other{{count} reminders}}"`. Vietnamese has no plural forms, so its message usually needs only `other`: `"{count, plural, other{{count} lời nhắc}}"`.
- `select` for a closed set chosen by the app: `"{status, select, charging{Charging} full{Full} other{On battery}}"`.

## Errors

- Domain errors carry no copy. A `GDException` (GHD-010) exposes `String getMessage(GDLocalizations strings)` that picks its `…Error` key; the widget shows `error.getMessage(context.gdStrings)`.
- Log messages stay English and never go through ARB (`LOGGING.md`).

## Formats

The design canvas sets these. `GDFormatters` produces them in the app language: `longDate`, `shortDate`, `time` (24 h `HH:mm` or 12 h `h:mm a`, see below), `decimal(value, fractionDigits)`, `dataSize`, `megabitsPerSecond`, `duration` and `weekdayInitials` (Monday first).

| Format     | en                  | vi                   |
| ---------- | ------------------- | -------------------- |
| Long date  | Tuesday, 8 December | Thứ Ba, 8 tháng 12   |
| Short date | Wed 9 Dec           | T4, 9/12             |
| Decimal    | 1.25 L · 48.2 Mb/s  | 1,25 L · 48,2 Mb/s   |
| Data size  | 350 MB · 1.4 GB     | 350 MB · 1,4 GB      |
| Duration   | 1h 52m · 3d 4h      | 1g 52p · 3n 4g       |
| Weekdays   | M T W T F S S       | T2 T3 T4 T5 T6 T7 CN |

- Data sizes are 1024-based, as in Android Settings: whole MB below 1 GB, then GB with one decimal below 10 and none from there on. Speeds have one decimal below 100 Mb/s.
- Durations show the two largest units and leave out a zero second one (`3d`, `2h`); seconds are dropped, not rounded; under a minute or negative is `0m`.
- Date names come from the data `GlobalMaterialLocalizations` loads, so use `GDFormatters` below a `MaterialApp`; a unit test first awaits `GlobalMaterialLocalizations.delegate.load(…)` (see `test/l10n/gd_formatters_test.dart`).
- Times are 24 h unless the user picks 12 h in Settings, in both languages, and the choice covers every time the app shows. `GDFormatters` takes a `GDHourFormat` (`twentyFourHour`: 09:41; `twelveHour`: 9:41 AM, 9:41 SA, noon 12:00 PM); `context.gdFormats` passes `twentyFourHour` while no choice is stored yet.
- Units (`L`, `%`, `Mb/s`, `GB`, `°`) are not translated.

## Translation Rules

- Brand and product words stay in English: GH Deck, Claude, Mac mini, Pomodoro, Macro.
- When only English copy is given, write the Vietnamese; when Vietnamese comes from the user or the design canvas, use it as given.
- Keep the meaning aligned; prefer natural Vietnamese over a literal translation. Match the tone of nearby keys.
- Vietnamese runs 20–30% longer: never shorten it to fit a layout; the layout grows (`WIDGET_GUIDE.md`).
- Do not change existing English copy unless asked to revise it.

## Tests

- `test/l10n/arb_test.dart` checks both files have the same keys, that each Vietnamese message uses every placeholder its `@key` declares, and that no message is empty. gen-l10n alone would silently fall back to English for a missing Vietnamese key.
- The test cannot see a placeholder dropped inside a plural or select branch (the selector already names it); review those by eye.
- A widget test that shows copy sets the phone language (`tester.platformDispatcher.localesTestValue`) and covers both en and vi; see `test/app_test.dart`.

## Common Mistakes

1. Adding a key to `app_en.arb` only, or forgetting `fvm flutter gen-l10n`.
2. A string literal in a widget, or a sentence glued together in Dart.
3. Formatting a number or date with `toString()` or by hand.
4. Importing `l10n/gen/gd_localizations.dart` instead of `l10n/gd_strings.dart`.
5. Translating a brand word or a unit.
