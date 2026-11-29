import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/game_session.dart';
import 'package:bloxie/game/logic/spawner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

GameSession _session(BoardState board) {
  final s = GameSession(spawner: Spawner())
    ..restoreForTest(
      GameState(
        board: board,
        tray: [single, h2, v3],
        score: 0,
        combo: 0,
        linesCleared: 0,
        moves: 0,
        isGameOver: false,
        reviveUsed: false,
      ),
    );
  return s;
}

void main() {
  group('perfect clear (classic mode)', () {
    test('awards a bonus when the move empties the board', () {
      final s = _session(BoardState.fromRows(['XXXXXXX.']));
      final outcome = s.place(0, 0, 7)!;
      expect(outcome.isPerfectClear, isTrue);
      expect(outcome.perfectClearBonus, GameConstants.perfectClearBonus);
      expect(
        s.state.score,
        outcome.score.points + GameConstants.perfectClearBonus,
      );
    });

    test('gives no bonus when blocks remain', () {
      final s = _session(BoardState.fromRows(['XXXXXXX.', 'X.......']));
      final outcome = s.place(0, 0, 7)!;
      expect(outcome.isPerfectClear, isFalse);
      expect(outcome.perfectClearBonus, 0);
    });

    test('gives no bonus when nothing was cleared', () {
      final s = _session(BoardState.empty());
      final outcome = s.place(0, 0, 0)!;
      expect(outcome.isPerfectClear, isFalse);
    });
  });
}
