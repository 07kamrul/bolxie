import 'dart:convert';

import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/game_session.dart';
import 'package:bloxie/game/logic/shape.dart';
import 'package:bloxie/game/logic/shapes_catalog.dart';

/// Versioned JSON form of a classic-mode [GameState] for "Continue".
/// Anything that does not validate decodes to null so a bad save is dropped
/// instead of crashing the game.
abstract final class GameSnapshot {
  static const int version = 1;

  /// Only an in-progress game that has had at least one move is worth saving.
  static bool shouldSave(GameState state) =>
      !state.isGameOver && state.moves > 0;

  static String encode(GameState state) => jsonEncode({
    'v': version,
    'board': state.board.toCells(),
    'tray': [for (final s in state.tray) s?.id],
    'score': state.score,
    'combo': state.combo,
    'lines': state.linesCleared,
    'moves': state.moves,
    'revive': state.reviveUsed,
  });

  static GameState? decode(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic> || map['v'] != version) return null;
      final board = _board(map['board']);
      final tray = _tray(map['tray']);
      final score = map['score'];
      final combo = map['combo'];
      final lines = map['lines'];
      final moves = map['moves'];
      final revive = map['revive'];
      if (board == null ||
          tray == null ||
          score is! int ||
          combo is! int ||
          lines is! int ||
          moves is! int ||
          revive is! bool ||
          score < 0 ||
          combo < 0 ||
          lines < 0 ||
          moves < 0) {
        return null;
      }
      return GameState(
        board: board,
        tray: List.unmodifiable(tray),
        score: score,
        combo: combo,
        linesCleared: lines,
        moves: moves,
        isGameOver: false,
        reviveUsed: revive,
      );
    } on FormatException {
      return null;
    }
  }

  static BoardState? _board(Object? raw) {
    if (raw is! List || raw.any((v) => v is! int || !_isValidCell(v))) {
      return null;
    }
    return BoardState.fromCells(raw.cast<int>());
  }

  static bool _isValidCell(int v) =>
      v == 0 ||
      v == BoardState.blockerValue ||
      (v >= 1 && v <= GameConstants.maxCellColorValue);

  static List<ShapeDef?>? _tray(Object? raw) {
    if (raw is! List || raw.length != GameConstants.trayCapacity) return null;
    final tray = <ShapeDef?>[];
    for (final id in raw) {
      if (id == null) {
        tray.add(null);
        continue;
      }
      if (id is! String) return null;
      final shape = ShapesCatalog.find(id);
      if (shape == null) return null;
      tray.add(shape);
    }
    return tray;
  }
}
