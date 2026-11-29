import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/placement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  group('Placement.linesCompletedBy', () {
    test('reports no lines on an empty board', () {
      final r = Placement.linesCompletedBy(BoardState.empty(), h3, 0, 0);
      expect(r.isEmpty, isTrue);
    });

    test('reports the row a placement would complete', () {
      final board = BoardState.fromRows(['XXXXX...']);
      final r = Placement.linesCompletedBy(board, h3, 0, 5);
      expect(r.rows, [0]);
      expect(r.cols, isEmpty);
    });

    test('reports a column and a row completed at once', () {
      final board = BoardState.fromRows([
        '.XXXXXXX',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
      ]);
      final r = Placement.linesCompletedBy(board, single, 0, 0);
      expect(r.rows, [0]);
      expect(r.cols, [0]);
    });

    test('does not mutate the board', () {
      final board = BoardState.fromRows(['XXXXX...']);
      Placement.linesCompletedBy(board, h3, 0, 5);
      expect(board.filledCount, 5);
    });

    test('returns none for an invalid placement', () {
      final r = Placement.linesCompletedBy(BoardState.empty(), h3, 0, 7);
      expect(r.isEmpty, isTrue);
    });
  });
}
