---
paths:
  - "**/*.dart"
---

# Dart

Lints: `very_good_analysis` with the overrides in `analysis_options.yaml`.
`flutter analyze` must be clean — fix the cause, don't add `// ignore:` unless
the lint is genuinely wrong for that line (and say why in the comment).

## Style and naming

- Files `snake_case.dart`, named after their main type
  (`level_select_screen.dart` → `LevelSelectScreen`).
- Types `PascalCase`, members `camelCase`, private with `_`. Constants are
  `static const` `camelCase` inside an `abstract final class` (Dart style),
  not `UPPER_SNAKE_CASE`.
- Booleans read as predicates: `isGameOver`, `hasSave`, `canRevive`.
- Imports: `package:bloxie/...` absolute imports in `lib/`; relative imports
  only for `test/helpers/`. Let `dart format` and `directives_ordering` sort.
- Comments explain *why*, not *what*. Doc-comment (`///`) non-obvious fields,
  constants and public methods.

## Immutability

- State and value classes are `@immutable` (or `Equatable`) with `final`
  fields, `const` constructors and `copyWith`.
- For nullable fields that `copyWith` must be able to clear, use the sentinel
  pattern already in `GameState.copyWith` (`Object? x = _unset`).
- Return new collections; don't mutate lists/maps you received. Use
  `List.unmodifiable` / `[...old, item]` for exposed collections.
- Prefer `final` locals; `var` only when reassigned.

## Types and null safety

- Avoid `dynamic` and `!`. If a `!` is needed, the invariant must be obvious
  from the surrounding lines.
- Use `sealed` classes / enums + exhaustive `switch` expressions for closed
  sets (modes, outcomes, goal types) instead of string or int tags.
- Use records for small multi-value returns instead of ad-hoc classes or
  `List`s.
- `abstract final class` for static-only holders (`GameConstants`,
  `PlatformInfo`, `Breakpoints`).

## Async and errors

- `async`/`await` over raw `then` chains. Don't leave futures that matter
  unawaited; use `unawaited(...)` explicitly for fire-and-forget.
- Service boundaries (ads, IAP, audio, review, consent) catch platform
  exceptions, log with `debugPrint('<area> failed: $e')`, and degrade
  gracefully — a failed ad or sound must never crash gameplay.
- Never swallow errors silently (empty `catch {}`); at minimum log them.
- Pure logic throws `ArgumentError`/`StateError` for programmer errors; it
  does not catch.
- No `print`. `debugPrint` only in service error paths.

## Functions and files

- Functions < ~50 lines; extract helpers instead of nesting > 3 levels; early
  returns over nested `if`s.
- Files stay focused: 200–400 lines typical, 800 max. Split large widgets and
  components into private sub-widgets or new files.
