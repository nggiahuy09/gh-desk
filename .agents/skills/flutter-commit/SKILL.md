---
name: "flutter-commit"
description: "Use when the user wants to commit Flutter code. Runs fvm dart format + fvm flutter analyze, splits the changed files into small, clearly scoped commits that are easy to review, then returns git add + git commit -m commands with commit messages in type(scope) style. Does NOT run git add/commit itself."
---

# Flutter Commit

Goal: help the user review their own code by splitting changes into small commits, each with one clear purpose. This skill only **suggests commands**; the user runs them.

## Hard rules

- **Always prefix with `fvm`** for every dart/flutter command: `fvm dart ...`, `fvm flutter ...`. Never call bare `dart` or `flutter`.
- **Never** run `git add`, `git commit`, `git push`, `git stash`, `git reset`, `git checkout`, or any other command that changes history or the index. Only read-only commands (`git status`, `git diff`, `git log`) and format/analyze commands are allowed.
- Reply in the language the user is writing in; write commit messages in **English**, short and concise.
- Do not add `Co-Authored-By` or any attribution line to the suggested commit messages.
- Never include sensitive files (`.env`, `*.jks`, `key.properties`, `google-services.json` containing secrets, `*.keystore`) in a commit; if they appear in the changes, warn the user and leave them out of the `git add` commands.

## Workflow

### 1. Check status

```bash
git status --short
git diff --stat
git diff --cached --stat
```

If there are no changes: report "Nothing to commit" and stop.
Untracked files are grouped like any other changed file.

### 2. Format (via fvm)

Format only the changed/untracked `.dart` files (not the whole project, to avoid unintended diffs):

```bash
git diff --name-only --diff-filter=ACMR HEAD -- '*.dart' > /tmp/changed.txt
git ls-files --others --exclude-standard -- '*.dart' >> /tmp/changed.txt
sort -u /tmp/changed.txt | xargs -r fvm dart format
```

If the project uses Melos (`melos.yaml`), work per affected package, still through `fvm`.

After formatting, run `git status --short` again to see which files were changed further by the formatter.

### 3. Analyze (via fvm)

```bash
fvm flutter analyze
```

- If there are **errors**: stop, list them (file:line, message), and suggest fixes. **Do not** output commit commands until the errors are resolved. Offer to fix them for the user.
- If there are only **warnings/info**: list them briefly, continue to step 4, and note them clearly at the end.
- If clean: state "analyze: no issues".

### 4. Group into small commits

Read `git diff` (and the contents of new files) to understand the purpose of each change, then group by **one logical purpose per commit**. Prefer splitting in this order (earlier commits are the foundation for later ones):

1. `chore` – deps/config: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.fvmrc`, `android/`, `ios/`, CI, `.gitignore`
2. `refactor` – structural changes without behavior change (moving/renaming files, extracting widgets/classes)
3. `feat` – new features, grouped by feature/module
4. `fix` – bug fixes, one commit per bug
5. `style`/`chore` – pure formatting, minor renames, comments
6. `test` – accompanying tests; prefer the same commit as the code under test if small, separate if large
7. `docs` – README, documentation

Splitting principles:
- One commit = one purpose, reviewable in a few minutes; aim for ≤ ~10 files or ≤ ~300 changed lines. If larger, split further by layer (`data` / `domain` / `presentation`) or by screen/widget.
- Each commit should build on its own where possible (avoid committing code that uses a class not yet committed).
- Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `pubspec.lock`) go in the same commit as the source file that produced them.
- Files with mixed-purpose changes: suggest `git add -p <file>` and state which hunks belong to which commit.
- Don't miss any file: in the end, every changed file must belong to exactly one commit (or be listed under "Not committed").

### 5. Write commit messages

Format: `type(scope): short description`

- `type`: `feat` | `fix` | `chore` | `refactor` (also `test`, `docs`, `style`, `perf` when truly appropriate)
- `scope`: short feature/module/layer name, lowercase, taken from the directory structure (e.g. `auth`, `home`, `wallet`, `deps`, `theme`, `router`)
- description: English, imperative mood, lowercase, no trailing period

**72-character rule (optimize every message):**
- The **entire subject line** (`type(scope): description`, prefix included) must be **≤ 72 characters**. Aim for **≤ 50** when it can be done without losing meaning; 50–72 is acceptable, never above 72.
- Count the characters of every subject before output. If one is over 72, rewrite it: cut filler words (`the`, `a`, `some`, `new`, `logic`, `functionality`), use shorter verbs (`add`, `fix`, `use`, `drop`, `move`), shorten the scope, or split the commit if the subject has to say "and".
- Never truncate with `...` and never cut a word in half.
- Describe the *what* in the subject, not file names.
- Body (only when the "why" really needs explaining): add it as a second `-m` (git puts a blank line between the subject and the body), and **hard-wrap every body line at 72 characters**. Keep it to a few short lines.
- Never put a 72+ character line in a body; wrap it across lines inside the quotes instead.

If `git log --oneline -20` shows the repo already has a different convention (e.g. capitalization, ticket ids), follow the repo's convention and say so.

## Output format

Return exactly this structure:

````
## Check results
- format: <number of files formatted / unchanged>
- analyze: <clean / N warnings / N errors>

## Commit 1/N — <short purpose>
Files:
- path/a.dart
- path/b.dart
```bash
git add path/a.dart path/b.dart
```

```bash
git commit -m "feat(auth): add login form validation"
```

(repeat for each commit)

## Commit message summary
| # | Message | Length | Files |
|---|---------|--------|-------|
| 1 | feat(auth): add login form validation | 37 | 2 |

## Notes
- Remaining warnings/info, files excluded from commits, hunks needing `git add -p`, etc.
````

Command conventions:
- Each commit gets **two separate bash blocks**, one command each: first `git add <specific files>` (all on one line), then `git commit -m "..."` (with a body: both `-m` on the same command). Never put both commands in one block, so each can be copied or run on its own. **Never** use `git add .` or `git add -A`.
- Quote paths with double quotes if they contain spaces or special characters.
- Order the commits in the sequence they should be run (foundations first).
- Before returning, verify every subject line is ≤ 72 characters (count it, don't estimate) and that the Length column in the summary table matches.

## Special cases

- **Files already staged**: remind the user to run `git restore --staged .` first if they want to re-split, or include the staged files in the plan.
- **Only one small purpose changed**: return a single commit; don't split artificially.
- **Not a Flutter project** (no `pubspec.yaml`): say so and ask whether to continue with git only.
- **`fvm` not working** (not installed, no `fvm use`, missing SDK): state the error clearly, **do not** fall back to bare `dart`/`flutter`; skip that step, note it in the results, and suggest the user run `fvm use`/`fvm install` — never assume a result.