import 'package:bloxie/core/constants/economy_constants.dart';
import 'package:bloxie/features/levels/bloc/level_progress_cubit.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/levels/levels_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/prefs.dart';

Future<LevelProgressCubit> makeCubit() async =>
    LevelProgressCubit(await makePrefs());

LevelResult win(int id, int stars) => LevelResult(
  levelId: id,
  won: true,
  stars: stars,
  score: 100,
  linesCleared: 2,
  movesUsed: 10,
);

LevelResult loss(int id) => LevelResult(
  levelId: id,
  won: false,
  stars: 0,
  score: 50,
  linesCleared: 1,
  movesUsed: 10,
);

void main() {
  test('level 1 unlocked by default', () async {
    final cubit = await makeCubit();
    expect(cubit.state.isUnlocked(1), isTrue);
    expect(cubit.state.isUnlocked(2), isFalse);
  });

  test('winning a level unlocks the next one', () async {
    final cubit = await makeCubit();
    await cubit.completeLevel(win(1, 2));
    expect(cubit.state.isUnlocked(2), isTrue);
    expect(cubit.state.starsFor(1), 2);
  });

  test('losing records nothing', () async {
    final cubit = await makeCubit();
    final completion = await cubit.completeLevel(loss(1));
    expect(completion, LevelCompletion.none);
    expect(cubit.state.isUnlocked(2), isFalse);
  });

  test('best stars are kept across re-wins', () async {
    final prefs = await makePrefs();
    final cubit = LevelProgressCubit(prefs);
    await cubit.completeLevel(win(1, 3));
    final completion = await cubit.completeLevel(win(1, 1));
    expect(completion.isNewBest(1), isFalse);
    expect(completion.coinsAwarded, 0);
    expect(cubit.state.starsFor(1), 3);
    // Fresh cubit over the same prefs keeps the stored state.
    final reloaded = LevelProgressCubit(prefs);
    expect(reloaded.state.starsFor(1), 3);
    expect(reloaded.state.isUnlocked(2), isTrue);
  });

  test('unlocks never regress', () async {
    final prefs = await makePrefs();
    final cubit = LevelProgressCubit(prefs);
    await cubit.completeLevel(win(3, 1));
    await cubit.completeLevel(win(1, 1));
    expect(cubit.state.highestUnlocked, 4);
  });

  test('coins are paid only for newly earned stars', () async {
    final cubit = await makeCubit();
    final first = await cubit.completeLevel(win(1, 1));
    expect(first.coinsAwarded, EconomyConstants.levelStarCoins[0]);
    final replay = await cubit.completeLevel(win(1, 1));
    expect(replay.coinsAwarded, 0);
    final better = await cubit.completeLevel(win(1, 3));
    expect(
      better.coinsAwarded,
      EconomyConstants.levelStarCoins[2] - EconomyConstants.levelStarCoins[0],
    );
  });

  test(
    'worldCompleted fires once when the last level of a world is won',
    () async {
      final cubit = await makeCubit();
      var last = LevelCompletion.none;
      for (var id = 1; id <= 10; id++) {
        last = await cubit.completeLevel(win(id, 1));
      }
      expect(last.worldCompleted, isTrue);
      expect(cubit.state.isWorldComplete(1), isTrue);
      final again = await cubit.completeLevel(win(10, 2));
      expect(again.worldCompleted, isFalse);
    },
  );

  test('star totals and current level', () async {
    final cubit = await makeCubit();
    await cubit.completeLevel(win(1, 3));
    await cubit.completeLevel(win(2, 2));
    expect(cubit.state.starsInWorld(1), 5);
    expect(cubit.state.totalStars, 5);
    expect(cubit.state.currentLevel, 3);
  });

  test('stored unlock beyond the catalog is clamped', () async {
    final prefs = await makePrefs();
    await prefs.setHighestUnlockedLevel(999);
    expect(LevelProgressCubit(prefs).state.currentLevel, LevelsCatalog.count);
  });
}
