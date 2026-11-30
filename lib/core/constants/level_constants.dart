/// Tunable rules for level mode. Keep magic numbers here.
abstract final class LevelConstants {
  /// Share of the move limit that must remain at the win for a bonus star.
  static const double efficientMovesRatio = 0.25;

  /// Moves granted by the one-time "out of moves" rewarded continue.
  static const int extraMoves = 5;

  /// Moves-left count at or below which the HUD warns the player.
  static const int lowMovesWarning = 3;

  /// Weight multiplier for shapes of a clear-color goal's color.
  static const int goalColorWeightBoost = 3;

  /// Number of worlds in the catalog.
  static const int worldCount = 5;

  /// Max stars per level.
  static const int maxStars = 3;
}
