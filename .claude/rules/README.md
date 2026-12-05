# Bloxie project rules

Project-scoped rules for Claude Code. Files with a `paths:` frontmatter load
only when Claude works on matching files; files without it load always.

| File | Loads for | Covers |
|---|---|---|
| [architecture.md](architecture.md) | `lib/**` | Layers, boundaries, DI, constants, persistence, SOLID/DRY |
| [dart.md](dart.md) | `**/*.dart` | Language idioms, immutability, async, errors, lints |
| [flutter.md](flutter.md) | Flutter UI files | Widgets, theming, responsive layout, accessibility, perf |
| [state-bloc.md](state-bloc.md) | `lib/features/**`, `lib/app.dart` | Cubit + equatable state patterns |
| [game-flame.md](game-flame.md) | `lib/game/**` | Pure rules vs Flame rendering, game loop, hot-path perf |
| [testing.md](testing.md) | `test/**` | Test layout, fakes, bloc_test, responsive widget tests |
| [platform-web.md](platform-web.md) | services, web, tool, android, ios | Platform detection, web/itch.io, ads/IAP, secrets, builds |

## Precedence

1. `AGENTS.md` / `CLAUDE.md` — project source of truth. These rules expand on
   them; if they ever disagree, AGENTS.md wins and the rule should be fixed.
2. These project rules.
3. Global ECC rules (`~/.claude/rules/ecc/common/*`) — generic coding style,
   testing, git and security. Not repeated here.

When a rule here disagrees with the code, check whether the code is the
deliberate exception (see AGENTS.md "Platform notes") before "fixing" it.

## Sources

Adapted from [cursorrules.org](https://cursorrules.org/) (community rules
originating in the awesome-cursorrules collection), rewritten for this stack:

- Flutter Expert — `/article/flutter-app-expert-cursorrules-prompt-file`
- Flutter Development Best Practices — `/article/flutter-cursor-mdc-file`
- Optimize (DRY, SOLID Principles) — `/article/optimize-dry-solid-principles-cursorrules-prompt-f`
- Principles and Best Practices for Writing Clean Code — `/article/github-cursorrules-prompt-file-instructions`
- Pygame Development Best Practices (game-loop / asset ideas only) — `/article/pygame-cursor-mdc-file`

Deliberately **not** adopted: Riverpod, GetX, Provider, freezed, go_router,
`Either`-based error handling, Firebase, clean-architecture
`data/domain/presentation` folders, certificate pinning / OAuth guidance.
Bloxie uses Cubit + equatable, `Navigator`, get_it, and has no backend.

cursorrules.org has no Dart-language, Flame or BLoC-specific rules; those
files are written from this repository's own conventions.
