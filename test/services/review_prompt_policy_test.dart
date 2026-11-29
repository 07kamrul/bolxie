import 'package:bloxie/core/constants/review_config.dart';
import 'package:bloxie/services/review/review_prompt_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/prefs.dart';

void main() {
  final now = DateTime(2026, 11, 30);

  test('does not prompt before the minimum number of games', () async {
    final policy = ReviewPromptPolicy(await makePrefs());
    expect(
      policy.shouldPrompt(
        isNewBest: true,
        gamesPlayed: ReviewConfig.minGamesPlayed - 1,
        now: now,
      ),
      isFalse,
    );
  });

  test('does not prompt when the game was not a new best', () async {
    final policy = ReviewPromptPolicy(await makePrefs());
    expect(
      policy.shouldPrompt(
        isNewBest: false,
        gamesPlayed: ReviewConfig.minGamesPlayed,
        now: now,
      ),
      isFalse,
    );
  });

  test('prompts on a new best once enough games are played', () async {
    final policy = ReviewPromptPolicy(await makePrefs());
    expect(
      policy.shouldPrompt(
        isNewBest: true,
        gamesPlayed: ReviewConfig.minGamesPlayed,
        now: now,
      ),
      isTrue,
    );
  });

  test('does not prompt again inside the cooldown window', () async {
    final prefs = await makePrefs();
    final policy = ReviewPromptPolicy(prefs);
    await policy.markPrompted(now);

    expect(
      policy.shouldPrompt(
        isNewBest: true,
        gamesPlayed: 50,
        now: now.add(ReviewConfig.cooldown - const Duration(days: 1)),
      ),
      isFalse,
    );
  });

  test('prompts again once the cooldown has passed', () async {
    final prefs = await makePrefs();
    final policy = ReviewPromptPolicy(prefs);
    await policy.markPrompted(now);

    expect(
      policy.shouldPrompt(
        isNewBest: true,
        gamesPlayed: 50,
        now: now.add(ReviewConfig.cooldown),
      ),
      isTrue,
    );
  });
}
