/// Tunable gameplay constants. Keep magic numbers here.
abstract final class GameConstants {
  static const int gridSize = 8;
  static const int cellCount = gridSize * gridSize;
  static const int trayCapacity = 3;

  /// Max distance (in cells) a dropped shape may be snapped to a valid spot.
  static const int snapRadius = 1;

  /// Gap between the thumb and the dragged piece's bottom, in cell heights.
  static const double dragLiftCells = 0.9;

  /// Max attempts the spawner makes to find a fair tray before forcing one.
  static const int spawnRetries = 24;

  // Scoring
  static const int lineBonusBase = 10;
  static const int streakInterval = 5;
  static const int streakBonus = 50;
  static const int bigComboLines = 3;

  /// Flat bonus for emptying the whole board (classic mode only).
  static const int perfectClearBonus = 300;

  /// Highest valid colour cell value (colorIndex + 1) in a saved board.
  static const int maxCellColorValue = 32;

  // Revive
  static const int reviveAreaSize = 3;

  // Effects
  static const double placeBounceSeconds = 0.18;
  static const double clearAnimSeconds = 0.38;
  static const double comboPopupSeconds = 0.9;
  static const double shakeSeconds = 0.35;
  static const int maxParticles = 160;
  static const int particlesPerCell = 3;

  // Hints
  static const int hintLineScore = 1000;
  static const int hintHolePenalty = 150;
  static const int hintContactScore = 12;
  static const int hintSurvivalScore = 80;

  /// Seconds before another free hint can be requested.
  static const int hintCooldownSeconds = 20;

  // Spawner assist
  /// Board fill ratio above which the spawner favours helpful shapes.
  static const double assistFillRatio = 0.65;
  static const int assistWeightBoost = 3;

  /// Max placements explored when proving a tray is playable in some order.
  static const int playableSearchBudget = 4000;

  // Danger
  /// Number of legal tray moves at or below which the board shows danger.
  static const int dangerMoveThreshold = 2;
}
