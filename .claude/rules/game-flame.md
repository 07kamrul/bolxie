---
paths:
  - "lib/game/**"
  - "lib/features/game_screen/**"
  - "lib/services/audio/**"
---

# Game logic & Flame rendering

Game-loop / asset / state-machine ideas adapted from cursorrules.org
"Pygame Development Best Practices"; the rest follows Bloxie's design.

## The boundary (most important rule)

| `lib/game/logic`, `lib/game/levels` | `lib/game/components`, `block_game.dart` |
|---|---|
| Pure Dart rules: placement, line clear, scoring, spawner, revive, hints, snapshot | Flame `Component`s: drawing, animation, input, particles, popups |
| Immutable `GameState` / `BoardState`, `@immutable` value types | Mutable per-frame animation state |
| May import `dart:*`, `core/constants`, `flutter/foundation.dart` | May import Flame, `dart:ui`, theme, logic |
| **No** Flame, widgets, services, audio, time, `sl` | **No** game rules — ask `GameSession` |

- A rule change is a change in `logic/` with a unit test; components only
  render the outcome.
- `GameSession` swaps in a new `GameState` per move — that is what makes undo,
  revive and save/resume trivial. Never mutate a `GameState`/`BoardState` in
  place; never keep a second source of truth for score or board in a
  component.
- Moves return outcome objects (`PlaceOutcome`) describing what happened; the
  view animates from those, it doesn't re-derive them.
- Randomness is injected (`Spawner(random: …)`) so logic is deterministic in
  tests. Don't call `Random()` without an injectable seed/source in logic.

## Game loop

- Flame drives the loop. Put time-based motion in `update(double dt)` and
  scale by `dt` — never assume a fixed frame rate.
- `render(Canvas)` only draws; no state changes, no allocations, no logic.
- Animations are driven by timers/progress values advanced in `update`, and
  must respect `reduceMotion` (skip shake, thin particles).
- Game modes (classic / level, playing / paused / game over) are explicit
  state, not scattered booleans across components.

## Hot-path performance

- No allocations per frame in `update`/`render`: create `Paint`, `Path`,
  `RRect`, lists once (`late final`) and reuse. Use typed lists
  (`Float32List`, `Int8List`) for per-cell animation state, as
  `BoardComponent` does.
- Cache static drawing (grid) as a `Picture`; rebuild only on relayout/skin
  change.
- Recompute layout only on resize via `GameLayout` / `relayout(...)`, not per
  frame.
- Particle and popup counts are bounded by constants; pool/reuse rather than
  spawning unbounded components.
- Profile before optimizing; don't trade clarity for speculative gains.

## Input

- Drag/drop maps screen → board coordinates via `GameLayout`; snapping
  tolerance comes from `GameConstants.snapRadius`, not inline numbers.
- Input handlers call `GameSession` and react to its outcome; they never
  edit the board directly.

## Audio, haptics, assets

- Play sounds via `AudioService` (pooled `FlameAudio`, preloaded in
  `warmUpServices`) and haptics via `HapticsService`; both honor settings and
  must fail silently-but-logged.
- New sound files: add to `Sfx.all`, keep them small (OGG/short WAV),
  regenerate placeholders with `python tool/gen_sfx.py`.
- Declare new assets in `pubspec.yaml`; delete unused ones.

## Levels and content

- Levels are data (`LevelSpec` in `levels_catalog.dart`); shapes are data
  (`shapes_catalog.dart`). Add content by adding entries, validated by
  `test/game/levels/levels_catalog_test.dart`.
- Tuning values (bonuses, retries, sizes) live in `GameConstants` /
  `LevelConstants`.
