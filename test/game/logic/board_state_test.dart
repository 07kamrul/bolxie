import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BoardState construction', () {
    test('empty board has no filled cells', () {
      final board = BoardState.empty();

      expect(board.isEmpty, isTrue);
      expect(board.filledCount, 0);
      expect(board.toCells(), hasLength(GameConstants.cellCount));
    });

    test('fromRows fills every non-dot character', () {
      final board = BoardState.fromRows(['X.X', '.#.']);

      expect(board.isFilled(0, 0), isTrue);
      expect(board.isFilled(0, 1), isFalse);
      expect(board.isFilled(0, 2), isTrue);
      expect(board.isFilled(1, 1), isTrue);
      expect(board.filledCount, 3);
    });

    test('fromCells rejects a list of the wrong length', () {
      expect(BoardState.fromCells(const [0, 1, 2]), isNull);
    });

    test('fromCells round-trips toCells', () {
      final original = BoardState.fromRows(['XX', '.X']);

      final restored = BoardState.fromCells(original.toCells());

      expect(restored, original);
    });

    test('fromCells copies its input so later mutation does not leak', () {
      final cells = List<int>.filled(GameConstants.cellCount, 0);
      final board = BoardState.fromCells(cells)!;

      cells[0] = 1;

      expect(board.isFilled(0, 0), isFalse);
    });
  });

  group('BoardState immutability', () {
    test('withCells returns a new board and leaves the original untouched', () {
      final original = BoardState.empty();

      final next = original.withCells([0, 9], 3);

      expect(original.isEmpty, isTrue);
      expect(next.at(0, 0), 3);
      expect(next.at(1, 1), 3);
      expect(next.filledCount, 2);
    });

    test('toCells is unmodifiable', () {
      final cells = BoardState.empty().toCells();

      expect(() => cells[0] = 1, throwsUnsupportedError);
    });
  });

  group('BoardState queries', () {
    test('indexOf is row-major over the grid', () {
      expect(BoardState.indexOf(0, 0), 0);
      expect(BoardState.indexOf(1, 0), GameConstants.gridSize);
      expect(
        BoardState.indexOf(
          GameConstants.gridSize - 1,
          GameConstants.gridSize - 1,
        ),
        GameConstants.cellCount - 1,
      );
    });

    test('blockerCount counts only blocker cells', () {
      final board = BoardState.empty()
          .withCells([0, 1], BoardState.blockerValue)
          .withCells([2], 4);

      expect(board.blockerCount, 2);
      expect(board.filledCount, 3);
    });

    test('colorIndexOf maps a stored value back to its palette index', () {
      expect(BoardState.colorIndexOf(1), 0);
      expect(BoardState.colorIndexOf(5), 4);
    });

    test('boards with equal cells are equal and share a hashCode', () {
      final a = BoardState.fromRows(['X.']);
      final b = BoardState.fromRows(['X.']);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(BoardState.empty()));
    });
  });
}
