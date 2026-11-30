import 'dart:math';

import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/line_clear.dart';
import 'package:bloxie/game/logic/placement.dart';
import 'package:bloxie/game/logic/shape.dart';
import 'package:bloxie/game/logic/shapes_catalog.dart';

/// Deals trays of shapes with a fairness guarantee: if any shape can still be
/// placed on the board, at least one tray entry is placeable.
class Spawner {
  Spawner({
    Random? random,
    List<ShapeDef>? catalog,
    this.bigShapeBias = 0,
    this.favoredColorIndex,
  }) : _random = random ?? Random(),
       _catalog = catalog ?? ShapesCatalog.all;

  /// 0.0–1.0 extra weight factor for big shapes, independent of score.
  /// Level mode sets this from the level spec; classic mode uses 0.
  final double bigShapeBias;

  /// Level mode with a clear-color goal: shapes of this color are dealt
  /// more often so the goal is always reachable.
  final int? favoredColorIndex;

  final Random _random;
  final List<ShapeDef> _catalog;

  /// Score at which large shapes reach their maximum extra weight.
  static const int _difficultyScoreCap = 3000;
  static const int _bigShapeCells = 5;

  List<ShapeDef?> nextTray(BoardState board, {int score = 0}) {
    final weights = _assistedWeights(board, _weightsFor(score));
    final total = weights.fold<int>(0, (a, b) => a + b);

    List<ShapeDef> draw() => List.generate(
      GameConstants.trayCapacity,
      (_) => _pickWeighted(weights, total),
    );

    // Preferred: varied tray that can be fully played in some order.
    for (var i = 0; i < GameConstants.spawnRetries; i++) {
      final tray = draw();
      if (_isVaried(tray) && hasPlayableOrder(board, tray)) return tray;
    }
    // Fallback: at least one placeable shape.
    for (var i = 0; i < GameConstants.spawnRetries; i++) {
      final tray = draw();
      if (tray.any((s) => Placement.anyFit(board, s))) return tray;
    }

    // Forced fairness: swap one slot for a shape known to fit.
    final tray = draw();
    final fitting = _catalog.where((s) => Placement.anyFit(board, s)).toList();
    if (fitting.isNotEmpty) {
      tray[_random.nextInt(tray.length)] =
          fitting[_random.nextInt(fitting.length)];
    }
    return tray;
  }

  /// True when some ordering lets every non-null shape be placed, counting
  /// lines cleared by earlier placements. Search is bounded so spawning stays
  /// cheap; running out of budget counts as playable (never blocks a deal).
  static bool hasPlayableOrder(BoardState board, List<ShapeDef?> tray) {
    final shapes = tray.whereType<ShapeDef>().toList();
    final budget = _Budget(GameConstants.playableSearchBudget);
    return _search(board, shapes, budget);
  }

  static bool _search(BoardState board, List<ShapeDef> left, _Budget budget) {
    if (left.isEmpty) return true;
    for (var i = 0; i < left.length; i++) {
      final shape = left[i];
      final rest = [...left.sublist(0, i), ...left.sublist(i + 1)];
      for (var r = 0; r <= GameConstants.gridSize - shape.rows; r++) {
        for (var c = 0; c <= GameConstants.gridSize - shape.cols; c++) {
          if (!Placement.canPlace(board, shape, r, c)) continue;
          if (budget.exhausted) return true;
          final placed = Placement.place(board, shape, r, c, 1);
          final next = LineClear.apply(placed, LineClear.find(placed));
          if (_search(next, rest, budget)) return true;
        }
      }
    }
    return false;
  }

  static bool _isVaried(List<ShapeDef> tray) =>
      tray.length < 2 || tray.map((s) => s.id).toSet().length > 1;

  /// On crowded boards, boost shapes that can complete a line.
  List<int> _assistedWeights(BoardState board, List<int> weights) {
    final fill = board.filledCount / GameConstants.cellCount;
    if (fill < GameConstants.assistFillRatio) return weights;
    return [
      for (var i = 0; i < weights.length; i++)
        if (_canComplete(board, _catalog[i]))
          weights[i] * GameConstants.assistWeightBoost
        else
          weights[i],
    ];
  }

  static bool _canComplete(BoardState board, ShapeDef shape) {
    for (var r = 0; r <= GameConstants.gridSize - shape.rows; r++) {
      for (var c = 0; c <= GameConstants.gridSize - shape.cols; c++) {
        if (!Placement.linesCompletedBy(board, shape, r, c).isEmpty) {
          return true;
        }
      }
    }
    return false;
  }

  /// Big shapes get slightly heavier as the score grows, plus any constant
  /// [bigShapeBias] configured for level mode.
  List<int> _weightsFor(int score) {
    final scoreBonus =
        min(score, _difficultyScoreCap) * 100 ~/ _difficultyScoreCap;
    final bonus = scoreBonus + (bigShapeBias * 100).round();
    final favored = favoredColorIndex;
    return [
      for (final s in _catalog)
        (s.cellCount >= _bigShapeCells
                ? s.weight * (100 + bonus) ~/ 100
                : s.weight) *
            (s.colorIndex == favored ? LevelConstants.goalColorWeightBoost : 1),
    ];
  }

  ShapeDef _pickWeighted(List<int> weights, int total) {
    var roll = _random.nextInt(total);
    for (var i = 0; i < weights.length; i++) {
      roll -= weights[i];
      if (roll < 0) return _catalog[i];
    }
    return _catalog.last;
  }
}

class _Budget {
  _Budget(this._left);

  int _left;

  bool get exhausted => --_left < 0;
}
