import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/hint_solver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  group('HintSolver.best', () {
    test('returns null when the tray is empty', () {
      expect(HintSolver.best(BoardState.empty(), [null, null, null]), isNull);
    });

    test('returns null when nothing fits', () {
      final full = BoardState.fromRows(List.filled(8, 'XXXXXXXX'));
      expect(HintSolver.best(full, [single, h2, null]), isNull);
    });

    test('prefers the move that clears a line', () {
      final board = BoardState.fromRows(['XXXXX...']);
      final hint = HintSolver.best(board, [h3, single, null]);
      expect(hint, isNotNull);
      expect(hint!.slot, 0);
      expect(hint.row, 0);
      expect(hint.col, 5);
    });

    test('skips empty tray slots', () {
      final hint = HintSolver.best(BoardState.empty(), [null, null, single]);
      expect(hint!.slot, 2);
    });

    test('returns a placeable move', () {
      final board = BoardState.fromRows(['X.X.X.X.', '.X.X.X.X']);
      final hint = HintSolver.best(board, [sq2, h2, v3])!;
      expect(hint.row, inInclusiveRange(0, 7));
      expect(hint.col, inInclusiveRange(0, 7));
    });
  });
}
