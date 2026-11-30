import 'dart:math';

import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/game_session.dart';
import 'package:bloxie/game/logic/shapes_catalog.dart';
import 'package:bloxie/game/logic/spawner.dart';
import 'package:flutter_test/flutter_test.dart';

const _linesSpec = LevelSpec(
  id: 950,
  world: 1,
  title: 't',
  goal: LevelGoal.clearLines(5),
  starThresholds: [100, 200, 300],
  moveLimit: 1,
);

GameSession _oneMoveLeft() {
  final s = GameSession.level(_linesSpec, random: Random(1))..start();
  s.restoreForTest(
    s.state.copyWith(
      board: BoardState.empty(),
      tray: List.unmodifiable([ShapesCatalog.byId('single'), null, null]),
    ),
  );
  return s;
}

void main() {
  group('starsFor', () {
    const spec = LevelSpec(
      id: 951,
      world: 1,
      title: 't',
      goal: LevelGoal.reachScore(100),
      starThresholds: [100, 200, 300],
      moveLimit: 20,
    );

    test('uses score thresholds without a moves bonus', () {
      expect(starsFor(spec, 150, movesLeft: 0), 1);
      expect(starsFor(spec, 250, movesLeft: 0), 2);
      expect(starsFor(spec, 300, movesLeft: 0), 3);
    });

    test('adds one star when a quarter of the moves remain', () {
      expect(starsFor(spec, 150, movesLeft: 5), 2);
      expect(starsFor(spec, 150, movesLeft: 4), 1);
    });

    test('never exceeds three stars', () {
      expect(starsFor(spec, 999, movesLeft: 20), LevelConstants.maxStars);
    });
  });

  test('running out of moves reports outOfMoves with progress', () {
    final s = _oneMoveLeft();
    final result = s.place(0, 0, 0)!.levelResult!;
    expect(result.won, isFalse);
    expect(result.failReason, LevelFailReason.outOfMoves);
    expect(result.goalTarget, 5);
    expect(result.goalFraction, 0);
  });

  test('addMoves continues an out-of-moves run exactly once', () {
    final s = _oneMoveLeft()..place(0, 0, 0);
    expect(s.canAddMoves, isTrue);
    expect(s.addMoves(), isTrue);
    expect(s.state.movesLeft, LevelConstants.extraMoves);
    expect(s.canAddMoves, isFalse);
    expect(s.addMoves(), isFalse);
  });

  test('addMoves is refused while moves remain', () {
    final s = GameSession.level(_linesSpec, random: Random(1))..start();
    expect(s.addMoves(), isFalse);
  });

  test('spawner favours the goal color', () {
    int countColor(Spawner spawner) {
      var n = 0;
      for (var i = 0; i < 200; i++) {
        n += spawner
            .nextTray(BoardState.empty())
            .where((s) => s?.colorIndex == 3)
            .length;
      }
      return n;
    }

    final plain = countColor(Spawner(random: Random(7)));
    final favored = countColor(
      Spawner(random: Random(7), favoredColorIndex: 3),
    );
    expect(favored, greaterThan(plain));
  });
}
