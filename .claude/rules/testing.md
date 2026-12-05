---
paths:
  - "test/**"
---

# Testing

Generic TDD / coverage rules live in the global ECC `testing.md`; this file
covers how tests are done **in this repo**.

## Layout

| Area | Location | Style |
|---|---|---|
| Game rules | `test/game/logic/`, `test/game/levels/` | Plain `test()` on pure Dart, no Flame |
| Cubits | `test/features/<name>_cubit_test.dart` | `blocTest` |
| Services / policies | `test/services/` | Unit tests with fakes + `makePrefs` |
| Widgets / screens | `test/widgets/` | `testWidgets`, incl. responsive matrix |
| Core utils | `test/core/` | Unit tests |

New tests go in the folder matching their area above; mirror the `lib/` file
name (`spawner.dart` → `spawner_test.dart`).

## Helpers (reuse, don't re-invent)

- `test/helpers/prefs.dart` — `makePrefs({...})` builds a real
  `PrefsRepository` over mocked `SharedPreferences`. Use it instead of mocking
  `PrefsRepository`.
- `test/helpers/fakes.dart` — shape builders (`shape('id', ['XX'])`, `single`,
  `h3`, `sq2`, …) and fake services (`FakeReviewService`, `FakeShareService`).
- `test/helpers/fake_iap.dart` — fake IAP service.
- A new platform service gets its fake here, in the same change.
- Any decision logic in a service (enable gating, cooldowns, frequency
  policies) is unit-tested. Thin wrappers that only forward to a platform SDK
  (`AudioService` playback, `ConsentService`, `CrashReporter`) are exempt —
  keep logic out of them so the exemption stays honest.
- Prefer hand-written fakes; use `mocktail` only when verifying interactions
  a fake can't express. Avoid over-mocking.

## Writing tests

- Arrange–Act–Assert; names describe behavior: `'toggleSound flips and
  persists'`, `'returns no placement when board is full'`.
- Logic tests build boards/trays explicitly and inject `Random` / `Spawner`
  for determinism. No reliance on real randomness or wall-clock time.
- `blocTest`: assert the exact emitted states in `expect`, and persistence in
  `verify` (read back from the `PrefsRepository`).
- Widget tests: set `tester.view.physicalSize` / `devicePixelRatio` and
  `addTearDown(tester.view.reset)`. UI that changes layout must pass the
  sizes/text scales in `responsive_matrix_test.dart` without overflow.
- Every bug fix lands with a regression test that fails before the fix.

## Done means

```bash
flutter analyze   # clean
flutter test      # all green
```

Report real output. Never weaken or delete an assertion to make a test pass
unless the test itself is wrong — and say so.
