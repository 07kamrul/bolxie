---
paths:
  - "lib/features/**"
  - "lib/app.dart"
  - "lib/core/services/service_locator.dart"
---

# State management (flutter_bloc Cubits)

Bloxie uses **Cubits** with **equatable** states. Don't introduce Riverpod,
Provider-only state, GetX, `setState`-held app state, or full `Bloc` event
classes unless a feature truly needs event transforms.

## Structure

- `lib/features/<feature>/bloc/<name>_cubit.dart` with the state in a
  `part` file `<name>_state.dart` (`part of '<name>_cubit.dart';`), as in
  `settings_cubit.dart` / `settings_state.dart`. Tiny states may live in the
  cubit file.
- State extends `Equatable`, has a `const` constructor, `final` fields,
  `copyWith`, and lists **every** field in `props`.
- Cubits import no Flutter widgets/material — only `flutter_bloc`,
  `equatable`, services and logic. They must be testable without a widget
  tree.

## Behavior

- Constructor-inject dependencies (`PrefsRepository`, `WalletCubit`,
  `AnalyticsService`, …). Never call `sl` inside a cubit.
- Initial state is hydrated synchronously from `PrefsRepository` in the
  constructor; slow async init goes in an explicit `init()` called from
  `warmUpServices()`.
- Emit first, then persist (optimistic): `emit(state.copyWith(...)); await
  _prefs.setX(...)`. Persistence goes only through `PrefsRepository`.
- Never mutate `state`; always `emit` a new instance. Don't emit after
  `close()` (check `isClosed` after awaits in long flows).
- Cross-cubit coordination goes through constructor dependencies
  (`ShopCubit` spends via `WalletCubit`), not widgets calling two cubits in
  sequence.
- Model failures in state so the UI can show friendly feedback; don't throw
  from public cubit methods. The existing pattern is a one-shot user-facing
  message field consumed by a `BlocListener` snackbar (`PurchaseCubit`);
  use an enum status only when the UI must render distinct phases.
- Timeouts and delays inside cubits come from constants (`IapConfig`,
  `EconomyConstants`, …), not inline `Duration`s.

## Wiring

- App-level cubits: create in `setupServices()`, register as singletons, and
  expose in `app.dart` via `MultiBlocProvider` with `BlocProvider.value`.
- Today every cubit is app-level. If a screen ever needs its own cubit, use
  `BlocProvider(create: ...)` at that screen's root so it closes with the
  screen — don't register it in `sl`.
- UI reads with `context.watch`/`select`/`BlocBuilder` and calls methods via
  `context.read<T>()`; use `BlocListener` for one-off side effects
  (navigation, snacks, sounds).

## Tests

- Every public cubit method gets a `blocTest` asserting emitted states and,
  via `verify`, the persisted value (see `test/features/settings_cubit_test.dart`).
