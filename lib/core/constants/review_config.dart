/// Tunables for the in-app review prompt and score sharing.
abstract final class ReviewConfig {
  /// Games a player must finish before we ever ask for a rating.
  static const int minGamesPlayed = 5;

  /// Minimum gap between two rating prompts.
  static const Duration cooldown = Duration(days: 30);

  /// Pause after the game-over screen appears before asking for a rating.
  static const Duration promptDelay = Duration(seconds: 2);

  /// Public store/web link included when sharing a score.
  /// Replace with the live listing URL once published.
  static const String shareUrl =
      'https://play.google.com/store/apps/details'
      '?id=com.anshintech.bloxie';
}
