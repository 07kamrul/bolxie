import 'package:bloxie/core/platform/platform_info.dart';
import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/core/theme/breakpoints.dart';
import 'package:bloxie/features/common/reward_labels.dart';
import 'package:bloxie/features/game_screen/combo_meter.dart';
import 'package:bloxie/features/levels/level_goal_chip.dart';
import 'package:bloxie/game/block_game.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class GameHud extends StatelessWidget {
  const GameHud({
    required this.game,
    required this.bestScore,
    required this.onPause,
    required this.onUndo,
    required this.onHint,
    required this.hintReady,
    this.goal,
    this.showUndo = true,
    super.key,
  });

  final BlockGame game;
  final int bestScore;
  final VoidCallback onPause;
  final VoidCallback onUndo;
  final VoidCallback onHint;

  /// False while the free hint is cooling down.
  final ValueListenable<bool> hintReady;

  /// Level mode: shows goal progress and remaining moves instead of BEST.
  final LevelGoal? goal;

  /// Level mode can disable undo entirely.
  final bool showUndo;

  bool get _isLevelMode => goal != null;

  static const Duration _countUp = Duration(milliseconds: 350);

  /// Cross-fade between classic and level HUD content.
  static const Duration _modeSwitch = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact =
        Breakpoints.isCompactHeight(size) || Breakpoints.isCompactWidth(size);
    final scoreSize = isCompact ? 28.0 : 38.0;
    final iconSize = isCompact ? 30.0 : 36.0;
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: onPause,
              icon: const Icon(Icons.pause_circle_filled_rounded),
              iconSize: iconSize,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              tooltip: 'Pause',
            ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: game.score,
                builder: (_, score, _) {
                  final isNewBest = bestScore > 0 && score > bestScore;
                  return Semantics(
                    liveRegion: true,
                    label:
                        'Score $score, best ${isNewBest ? score : bestScore}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TweenAnimationBuilder<int>(
                            tween: IntTween(end: score),
                            duration: _countUp,
                            curve: Curves.easeOut,
                            builder: (_, v, _) => Text(
                              '$v',
                              style: TextStyle(
                                fontSize: scoreSize,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: _modeSwitch,
                          child: _isLevelMode
                              ? ValueListenableBuilder<int>(
                                  key: const ValueKey('goal'),
                                  valueListenable: game.goalProgress,
                                  builder: (_, progress, _) =>
                                      ValueListenableBuilder<int?>(
                                        valueListenable: game.movesLeft,
                                        builder: (_, moves, _) => LevelGoalChip(
                                          goal: goal!,
                                          progress: progress,
                                          movesLeft: moves,
                                        ),
                                      ),
                                )
                              : Text(
                                  isNewBest
                                      ? 'NEW BEST!'
                                      : 'BEST ${bestScore > score ? bestScore : score}',
                                  key: ValueKey(isNewBest),
                                  style: TextStyle(
                                    fontSize: AppTypography.caption,
                                    letterSpacing: 1.5,
                                    fontWeight: isNewBest
                                        ? FontWeight.w900
                                        : FontWeight.normal,
                                    color: isNewBest
                                        ? AppColors.gold
                                        : Colors.white70,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ComboMeter(combo: game.combo),
            ValueListenableBuilder<bool>(
              valueListenable: hintReady,
              builder: (_, ready, _) => IconButton(
                onPressed: ready ? onHint : null,
                iconSize: iconSize - 4,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                tooltip: 'Hint',
                icon: Icon(
                  Icons.lightbulb_rounded,
                  color: ready ? AppColors.gold : null,
                ),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: game.canUndo,
              builder: (_, canUndo, _) => IconButton(
                onPressed: showUndo && canUndo ? onUndo : null,
                iconSize: iconSize - 4,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                tooltip: RewardLabels.undoTooltip,
                icon: Badge(
                  label: const Icon(Icons.play_arrow, size: 10),
                  isLabelVisible: !PlatformInfo.isWeb && showUndo && canUndo,
                  child: const Icon(Icons.undo_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
