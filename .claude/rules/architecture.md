---
paths:
  - "lib/**"
---

# Architecture

## Layers and dependency direction

```
features/  (Flutter screens, widgets, cubits)
   │  depends on
   ▼
game/      block_game.dart + components/  (Flame rendering)
   │
   ▼
game/logic + game/levels   (pure rules, immutable state)
   │
   ▼
core/constants, core/theme tokens
services/  (ads, iap, audio, analytics, review, storage) ← used by features & game via DI
```

- Dependencies point **down** only. `game/logic` never imports `game/components`,
  `features/` or `services/`. `services/` never imports `features/` widgets.
- `lib/game/logic` and `lib/game/levels` must not import Flame or Flutter
  widgets/material. `package:flutter/foundation.dart` is allowed (for
  `@immutable`, `listEquals`); nothing else from Flutter.
- The Flutter layer talks to the game through `BlockGame`'s public API and
  notifiers/callbacks (`onGameOver`, `onLevelEnd`, `onStateCommitted`), never
  by reaching into components.

## Feature folders

- One folder per feature under `lib/features/<feature>/`: screens and widgets
  at the folder root (`shop_screen.dart`, `theme_card.dart`), cubits in
  `bloc/` (`bloc/shop_cubit.dart`).
- Cross-feature widgets go in `lib/features/common/`. Don't import one
  feature's private widget from another — promote it to `common/` first.
- Organize by feature/domain, not by type. New feature → new folder.

## Dependency injection

- Register everything in `lib/core/services/service_locator.dart`
  (`setupServices()`), resolve with `sl<T>()`.
- Constructors take dependencies explicitly (`ShopCubit(prefs:, wallet:,
  analytics:)`); only composition roots call `sl`: `service_locator.dart`,
  `app.dart`, and screen `State` classes (in `initState`, event handlers or
  when constructing `BlockGame`, as `game_screen.dart` does). Never call `sl`
  in cubits, `lib/game/**`, services, or reusable widgets — pass the
  dependency in.
- Every platform service has an interface plus:
  - a real mobile impl (`StoreIapService`, `AdMobAdService`, …),
  - a Noop / web impl chosen via `PlatformInfo` (`NoopIapService`,
    `FreeRewardAdService`),
  - a fake in `test/helpers/` for tests.
- Slow non-critical init belongs in `warmUpServices()` (after first frame),
  not `setupServices()`.

## Constants and configuration

- No magic numbers in features, game or services. Put them in
  `lib/core/constants/` as `abstract final class XConstants { static const … }`
  with a doc comment explaining the value (see `game_constants.dart`).
- Layout thresholds go in `lib/core/theme/breakpoints.dart`; colors, spacing,
  radii and durations in `app_tokens.dart` (`AppColors`, `AppSpacing`, …) or
  the skins — not inline.

## Persistence

- `PrefsRepository` (`lib/services/storage/prefs_repository.dart`) is the
  only class that touches `SharedPreferences` (`service_locator.dart` only
  constructs it). Add a typed getter/setter there; never read raw keys
  elsewhere.
- Data restored from storage is untrusted: validate before use (see
  `game_snapshot.dart`, which rejects corrupt saved games).

## Design principles (from cursorrules "Optimize: DRY, SOLID")

- **Single responsibility:** one reason to change per class. Policies are
  separate classes (`InterstitialPolicy`, `ReviewPromptPolicy`), not `if`s
  scattered through screens.
- **Open/closed:** add shapes, levels or skins by extending catalogs
  (`shapes_catalog.dart`, `levels_catalog.dart`, `skins.dart`), not by
  branching on ids.
- **Interface segregation / dependency inversion:** depend on small service
  interfaces (`AdService`, `IapService`, `ReviewService`), not concrete SDKs.
- **DRY when repetition is real;** don't add abstractions speculatively.
- Follow the existing structure; propose a new module only when the current
  one genuinely can't hold the change.
