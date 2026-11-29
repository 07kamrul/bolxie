import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/line_clear.dart';
import 'package:bloxie/game/logic/placement.dart';
import 'package:bloxie/game/logic/shape.dart';
import 'package:flutter/foundation.dart';

/// A suggested move: tray [slot] placed with its top-left at ([row], [col]).
@immutable
class Hint {
  const Hint({required this.slot, required this.row, required this.col});

  final int slot;
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is Hint &&
      other.slot == slot &&
      other.row == row &&
      other.col == col;

  @override
  int get hashCode => Object.hash(slot, row, col);
}

/// Greedy one-move lookahead that scores every legal placement.
abstract final class HintSolver {
  static const int _n = GameConstants.gridSize;

  static Hint? best(BoardState board, List<ShapeDef?> tray) {
    Hint? bestHint;
    var bestScore = -(1 << 30);
    for (var slot = 0; slot < tray.length; slot++) {
      final shape = tray[slot];
      if (shape == null) continue;
      for (var r = 0; r <= _n - shape.rows; r++) {
        for (var c = 0; c <= _n - shape.cols; c++) {
          if (!Placement.canPlace(board, shape, r, c)) continue;
          final score = _score(board, tray, slot, shape, r, c);
          if (score > bestScore) {
            bestScore = score;
            bestHint = Hint(slot: slot, row: r, col: c);
          }
        }
      }
    }
    return bestHint;
  }

  /// Total legal (slot, row, col) moves; used for the danger indicator.
  static int legalMoveCount(BoardState board, List<ShapeDef?> tray) {
    var count = 0;
    for (final shape in tray) {
      if (shape == null) continue;
      for (var r = 0; r <= _n - shape.rows; r++) {
        for (var c = 0; c <= _n - shape.cols; c++) {
          if (Placement.canPlace(board, shape, r, c)) count++;
        }
      }
    }
    return count;
  }

  static int _score(
    BoardState board,
    List<ShapeDef?> tray,
    int slot,
    ShapeDef shape,
    int row,
    int col,
  ) {
    final placed = Placement.place(board, shape, row, col, 1);
    final cleared = LineClear.find(placed);
    final after = LineClear.apply(placed, cleared);

    var score = cleared.lineCount * GameConstants.hintLineScore;
    score -= _holes(after) * GameConstants.hintHolePenalty;
    score += _contact(board, shape, row, col) * GameConstants.hintContactScore;
    for (var i = 0; i < tray.length; i++) {
      final other = tray[i];
      if (i == slot || other == null) continue;
      if (Placement.anyFit(after, other)) {
        score += GameConstants.hintSurvivalScore;
      }
    }
    return score;
  }

  /// Empty cells fully enclosed by filled cells or walls.
  static int _holes(BoardState board) {
    var holes = 0;
    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        if (board.isFilled(r, c)) continue;
        if (_isBlocked(board, r - 1, c) &&
            _isBlocked(board, r + 1, c) &&
            _isBlocked(board, r, c - 1) &&
            _isBlocked(board, r, c + 1)) {
          holes++;
        }
      }
    }
    return holes;
  }

  /// Neighbouring filled cells or walls touched by the placed shape.
  static int _contact(BoardState board, ShapeDef shape, int row, int col) {
    var contact = 0;
    for (var i = 0; i < shape.cellCount; i++) {
      final r = row + shape.rowOffsets[i];
      final c = col + shape.colOffsets[i];
      for (final (dr, dc) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
        if (_isBlocked(board, r + dr, c + dc)) contact++;
      }
    }
    return contact;
  }

  static bool _isBlocked(BoardState board, int r, int c) =>
      r < 0 || c < 0 || r >= _n || c >= _n || board.isFilled(r, c);
}
