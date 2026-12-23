# Widget Guide

## Scope

Theme tokens, shared widgets, widget constraints and data shaping.

## Shared Widgets

In `lib/src/shared/widgets/`; prefer them over raw Flutter widgets.

- `GDPillButtonWidget`: the outlined pill of the lock-screen cards, at least 44 dp high. `isPrimary` fills it, `isSecondary` gives it quieter text, a null `onPressed` disables it.

## Theme Tokens

The design canvas is the source of truth; `lib/base/define/theme/` mirrors it.

- Two themes: `GDTheme.lock` (pure black, the app default) and `GDTheme.settings` (ivory). A Settings page wraps its subtree in `Theme(data: GDTheme.settings, …)`.
- Colours: `context.gdColors` — `background`, `surface`, `fill`, `line`, `lineStrong`, `text` / `textSecondary` / `textTertiary` (the 3 text levels), status `ok` / `warn` / `error`, `pageDot` for page indicator dots other than the current one, and `clay` for Claude quota only. Never a `Color(0x…)` literal in a widget.
- Text: `context.gdTextStyles` — `clock`, `display`, `value`, `title` (Source Serif 4, tabular figures), `body`, `label` (Be Vietnam Pro), `mono` (JetBrains Mono, units/IDs). Styles default to `text`; switch level with `.copyWith(color: colors.textTertiary)`.
- Icons: `RemixIcons.*_line` from `remixicon`, never Material `Icons`, so every screen uses the same line style.
- Spacing `GDSpacing` (4/8/12/16/24/32), radius `GDRadius` (control 8, tile 14, sheet 20, pill), motion `GDMotion` (page 200 ms, toggle 120 ms, ease-out).
- Lock screen has no shadows: separate with a 1 px `line` or 8 dp of black.
- Vietnamese copy runs 20–30% longer: let layouts grow, never shrink text; tile labels may wrap to two lines, values and buttons never truncate.
- Fonts are bundled in `assets/google_fonts/` with runtime fetching off. A new weight needs its `.ttf` there (named as google_fonts expects, e.g. `SourceSerif4-SemiBold.ttf`) or it will fail to load.
- Goldens are recorded and compared on Linux only (CI); macOS skips the pixel check and refuses `--update-goldens`. To re-record: Actions → CI → Run workflow with `update_goldens`, then commit the PNGs from the `goldens` artifact.

## Screen Constraints

- Landscape only, always on; the lock screen is pure black. Every page must fit any landscape screen, from a small phone to a tablet, without scrolling unless the page is a list. Never tune a size for one device: the OnePlus Ace 3 is only where PR screenshots come from.
- Burn-in: avoid large static bright areas; prefer low-luminance text on black.
- Sizes and spacing come from the theme tokens and the responsive helper, not literals.

## Responsive Layout

`context.gdLayout` (`lib/src/shared/helpers/layout/gd_layout.dart`) maps the 800×360 dp design canvas to the real screen. It reads `MediaQuery.sizeOf`, so a widget rebuilds only when the screen size changes.

- `scale`: the canvas-to-screen ratio on the tighter side, clamped to 0.8–1.5. `scaled(112.0)` turns a canvas size into a screen size.
- Scale display sizes only: the clock, tile values, tile padding and gaps. Body and label text keep their token size and never shrink.
- `breakpoint`, by the screen's shortest side: `compact` < 360 (small phones), `regular` 360–599 (phones, the design target), `expanded` ≥ 600 (tablets). Past the scale clamp, adapt by breakpoint: `compact` drops secondary lines, `expanded` shows more content instead of a bigger one.
- Always use the whole screen, never a panel's constraints, so every panel uses the same scale.
- Layout widget tests run on the three screens in `test/helpers/test_screen.dart` (`TestScreen.smallPhone`, `design`, `tablet`), set with `setTestScreen(tester, screen)`.
- Before pumping a layout or golden test, call `await loadAppFonts(tester)` (`test/helpers/app_fonts.dart`): it loads the theme's Google fonts and the Remix icon font. The default square test font measures text differently (it hides overflows the phone shows and reports ones it does not), icons draw blank, and fonts loaded by an earlier test make results depend on test order.

## Widget Constraints

- Order constructor parameters and fields per `CLAUDE.md` (Collections → UI types → user-defined → enums → complex → primitives → callbacks; by name within a group; `key` first). Pass arguments in the callee's declaration order.
- Avoid `Container`: use `DecoratedBox`, `Padding`, `SizedBox` or `ColoredBox` for a single concern.
- No functions returning widgets; write a private widget class in the same file.
- No `context.read()` in `build()` or builder callbacks (see `STATE_MANAGEMENT.md`).
- Rebuild narrowly: wrap only the part that changes in `BlocBuilder`/`BlocSelector`; a ticking clock must not rebuild its neighbours.

## Data Shaping Before Rendering

- Transform raw data into the final renderable collection first, then render it in one pass.
- Base fallbacks on the normalized output, not on raw fields.
- Drop invalid or empty values early.
- Use `List` (materialized with `.toList()`) when the UI needs indexing, `.length` or repeated traversal; `Iterable` only for one-pass transforms.
- Keep edge cases correct before making rendering DRY.
