---
paths:
  - "lib/features/**"
  - "lib/app.dart"
  - "lib/bootstrap.dart"
  - "lib/core/theme/**"
---

# Flutter UI

Adapted from cursorrules.org "Flutter Expert" and "Flutter Development Best
Practices", minus Riverpod/go_router/freezed (not used here).

## Imports

- Import `package:material_ui/material_ui.dart`, **not**
  `package:flutter/material.dart` (deprecated since Flutter 3.47; the
  codebase has migrated). Use `package:flutter/widgets.dart` when only
  widgets are needed.

## Widgets

- Keep widgets small and focused; treat them as pure functions of their
  inputs. Extract a sub-widget (class, not a `_buildX()` method) when a
  `build` grows past ~50 lines or nests deeply.
- `const` constructors and `const` instances wherever possible.
- No business logic in widgets: rules go to `lib/game/logic`, state changes go
  through a cubit, side effects (ads, IAP, review) through services.
- Prefer `StatelessWidget`; use `StatefulWidget` only for local ephemeral UI
  state (animation controllers, focus). Dispose every controller, ticker,
  subscription and `FocusNode` in `dispose()`.
- Use `Key`s on items that move or reorder in lists/grids.
- Reuse shared widgets from `lib/features/common/` (`GradientScaffold`,
  `PressableScale`, `CoinChip`, `ConstrainedContent`, `snack.dart`) before
  writing new ones.

## Theming

- Colors, radii, spacing, type and durations come from
  `lib/core/theme/app_tokens.dart` (`AppColors`, `AppSpacing`, `AppRadii`,
  `AppTypography`, `AppDurations`), `app_theme.dart` and the active
  `GameSkin`. No hex literals in feature code.
- Spacing on the scale (4/8/16/24/32/48) uses `AppSpacing.*`; caption text
  uses `AppTypography.caption`; card/chip corners use `AppRadii.*`.
- Off-scale one-off values (e.g. a 6 px gap, a pill radius) may stay literal
  **in the widget that owns them**; if a value repeats across widgets, add it
  to `app_tokens.dart` instead. Don't snap existing values onto the scale —
  that is a visual change and needs a design review.
- Animation durations are named `static const Duration _x = …` in the owning
  class (or `AppDurations` when shared), never inline at the call site.
- Material 3 via `app_theme.dart`; read `Theme.of(context)` /
  `context.watch<SettingsCubit>()` rather than hardcoding.

## Responsive layout

- All size decisions go through `Breakpoints`
  (`lib/core/theme/breakpoints.dart`): `classify`, `isWide`,
  `isCompactHeight`. Don't scatter raw width checks.
- Layouts must work at every size in `test/widgets/responsive_matrix_test.dart`
  (320×568 phone → 1280×800 desktop, including the 480×854 itch.io viewport,
  landscape phone) at text scale 1.0 and 1.3. No overflow stripes.
- Wrap wide content in `ConstrainedContent`; prefer `LayoutBuilder` /
  `MediaQuery.sizeOf` over `MediaQuery.of`.

## Accessibility

- Honor settings: `reduceMotion` (skip shake / heavy animation),
  `colorBlindMode` (patterns, never color alone), sound/haptics toggles.
- Interactive elements have tap targets ≥ 48 dp and `Semantics` /
  `tooltip` labels for icon-only buttons.
- Respect text scaling within `Breakpoints.minTextScale..maxTextScale`.
- Keyboard shortcuts must keep working on web/desktop.

## Performance

- Lists/grids with many children use `.builder` constructors.
- Avoid `Opacity`, `ClipPath` and `saveLayer`-heavy effects in animated
  subtrees; prefer `FadeTransition`/`AnimatedOpacity`. Use `RepaintBoundary`
  around frequently repainting regions (the game widget, confetti).
- Use `BlocSelector`/`context.select` to rebuild only on the fields a widget
  needs.
- Don't do work in `build` (no allocations of controllers, no sorting large
  lists, no prefs reads).

## Navigation and UX

- Plain `Navigator` with `MaterialPageRoute` / sheets, as existing screens do.
- User-facing errors are friendly snack/overlay messages (`snack.dart`), never
  raw exception text.
