import 'package:bloxie/core/constants/review_config.dart';
import 'package:bloxie/services/storage/prefs_repository.dart';

/// Decides when it is polite to ask for a store rating: only after a positive
/// moment (a new best), once the player has some history, and rarely.
class ReviewPromptPolicy {
  ReviewPromptPolicy(this._prefs);

  final PrefsRepository _prefs;

  bool shouldPrompt({
    required bool isNewBest,
    required int gamesPlayed,
    required DateTime now,
  }) {
    if (!isNewBest || gamesPlayed < ReviewConfig.minGamesPlayed) return false;
    final lastMs = _prefs.lastReviewPromptMs;
    if (lastMs == null) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
    return now.difference(last) >= ReviewConfig.cooldown;
  }

  Future<void> markPrompted(DateTime now) =>
      _prefs.setLastReviewPromptMs(now.millisecondsSinceEpoch);
}
