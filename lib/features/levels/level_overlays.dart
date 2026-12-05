import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/features/common/constrained_content.dart';
import 'package:bloxie/features/common/reward_labels.dart';
import 'package:bloxie/features/levels/level_goal_style.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:material_ui/material_ui.dart';

const _scrim = 0.8;

/// Goal fraction at or above which a loss is framed as "so close".
const _soCloseFraction = 0.75;

/// Shown before a level starts: goal, star targets, rules and, the first
/// time a mechanic appears, a short tip.
class LevelIntroOverlay extends StatelessWidget {
  const LevelIntroOverlay({
    required this.spec,
    required this.onStart,
    this.bestStars = 0,
    this.showTip = false,
    super.key,
  });

  final LevelSpec spec;
  final VoidCallback onStart;
  final int bestStars;

  /// True on the first level that uses this goal type.
  final bool showTip;

  @override
  Widget build(BuildContext context) {
    final type = spec.goal.type;
    final accent = LevelGoalStyle.color(type);
    final moves = spec.moveLimit;
    final t = spec.starThresholds;
    return ColoredBox(
      color: Colors.black.withValues(alpha: _scrim),
      child: ScrollableCenter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'LEVEL ${spec.id}',
              style: const TextStyle(
                fontSize: 18,
                letterSpacing: 3,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              spec.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            if (bestStars > 0) ...[
              const SizedBox(height: 6),
              _StarsRow(count: bestStars, size: 22),
            ],
            const SizedBox(height: 20),
            _Card(
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LevelGoalStyle.icon(type), color: accent, size: 30),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          spec.goalText,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _RuleBadge(
                        icon: Icons.touch_app_rounded,
                        label: moves == null
                            ? 'Unlimited moves'
                            : '$moves moves',
                      ),
                      if (!spec.undoAllowed)
                        const _RuleBadge(
                          icon: Icons.undo_rounded,
                          label: 'No undo',
                        ),
                      if (!spec.reviveAllowed)
                        const _RuleBadge(
                          icon: Icons.heart_broken_rounded,
                          label: 'No revive',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Card(
              child: Column(
                children: [
                  for (var i = 1; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StarsRow(count: i + 1, total: i + 1, size: 16),
                          const SizedBox(width: AppSpacing.sm),
                          Text('score ${t[i]}'),
                        ],
                      ),
                    ),
                  if (moves != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '+1 star for finishing with '
                      '${(moves * LevelConstants.efficientMovesRatio).ceil()}'
                      '+ moves left',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
            if (showTip) ...[
              const SizedBox(height: 12),
              _Card(
                color: accent.withValues(alpha: 0.18),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded, color: AppColors.gold),
                    const SizedBox(width: 10),
                    Expanded(child: Text(LevelGoalStyle.tip(type))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: onStart, child: const Text('START')),
          ],
        ),
      ),
    );
  }
}

/// Won: stars (revealed one by one), score, coins, then next / replay / map.
class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({
    required this.result,
    required this.coinsEarned,
    required this.isNewBest,
    required this.hasNextLevel,
    required this.isBusy,
    required this.onNext,
    required this.onReplay,
    required this.onLevels,
    this.worldCompleted = false,
    this.animate = true,
    super.key,
  });

  final LevelResult result;
  final int coinsEarned;
  final bool isNewBest;
  final bool worldCompleted;
  final bool hasNextLevel;
  final bool isBusy;

  /// False when reduce-motion is on.
  final bool animate;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: _scrim),
      child: ScrollableCenter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (worldCompleted)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  'WORLD COMPLETE!',
                  style: TextStyle(
                    fontSize: 18,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w900,
                    color: AppColors.gold,
                  ),
                ),
              ),
            const Text(
              'LEVEL CLEAR!',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            _StarsRow(count: result.stars, size: 48, animate: animate),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${result.score}',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900),
            ),
            if (isNewBest)
              const _RuleBadge(
                icon: Icons.auto_awesome_rounded,
                label: 'NEW BEST',
                color: AppColors.gold,
              ),
            const SizedBox(height: AppSpacing.sm),
            if (coinsEarned > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Text(
                    '+$coinsEarned',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              )
            else if (result.stars < LevelConstants.maxStars)
              const Text(
                'Beat your best stars to earn more coins',
                style: TextStyle(color: Colors.white70),
              ),
            const SizedBox(height: AppSpacing.lg),
            if (hasNextLevel) ...[
              FilledButton(
                onPressed: isBusy ? null : onNext,
                child: const Text('NEXT LEVEL'),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.tonal(
              onPressed: isBusy ? null : onReplay,
              child: Text(
                result.stars < LevelConstants.maxStars
                    ? 'TRY FOR 3★'
                    : 'REPLAY',
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isBusy ? null : onLevels,
              child: const Text('LEVELS'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lost: why, how close, then continue / retry / map.
class LevelFailedOverlay extends StatelessWidget {
  const LevelFailedOverlay({
    required this.result,
    required this.canRevive,
    required this.isBusy,
    required this.onRevive,
    required this.onRetry,
    required this.onLevels,
    this.canAddMoves = false,
    this.onAddMoves,
    super.key,
  });

  final LevelResult result;

  /// Board jammed and a revive is still available.
  final bool canRevive;

  /// Ran out of moves and the extra-moves continue is still available.
  final bool canAddMoves;
  final bool isBusy;
  final VoidCallback onRevive;
  final VoidCallback? onAddMoves;
  final VoidCallback onRetry;
  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) {
    final fraction = result.goalFraction;
    final isClose = fraction >= _soCloseFraction;
    return ColoredBox(
      color: Colors.black.withValues(alpha: _scrim),
      child: ScrollableCenter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LevelGoalStyle.failReason(result.failReason).toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSpacing.md),
            if (result.goalTarget > 0)
              _Card(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 10,
                        color: isClose ? AppColors.gold : AppColors.blue,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Goal ${result.goalProgress} / ${result.goalTarget}'
                      '${isClose ? ' · so close!' : ''}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Score ${result.score}',
              style: const TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (canAddMoves && onAddMoves != null) ...[
              FilledButton.icon(
                onPressed: isBusy ? null : onAddMoves,
                icon: const Icon(Icons.add_circle_rounded),
                label: Text(RewardLabels.extraMoves(LevelConstants.extraMoves)),
              ),
              const SizedBox(height: 12),
            ],
            if (canRevive) ...[
              FilledButton.icon(
                onPressed: isBusy ? null : onRevive,
                icon: const Icon(Icons.favorite),
                label: Text(RewardLabels.revive),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.tonal(
              onPressed: isBusy ? null : onRetry,
              child: const Text('RETRY'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isBusy ? null : onLevels,
              child: const Text('LEVELS'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color ?? Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: child,
      ),
    );
  }
}

class _RuleBadge extends StatelessWidget {
  const _RuleBadge({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white70;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontSize: AppTypography.caption,
              fontWeight: FontWeight.w700,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class _StarsRow extends StatelessWidget {
  const _StarsRow({
    required this.count,
    this.total = LevelConstants.maxStars,
    this.size = 44,
    this.animate = false,
  });

  final int count;
  final int total;
  final double size;
  final bool animate;

  static const _stagger = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count of $total stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < total; i++) _star(i)],
      ),
    );
  }

  Widget _star(int i) {
    final earned = i < count;
    final icon = Icon(
      earned ? Icons.star_rounded : Icons.star_outline_rounded,
      color: earned ? AppColors.gold : Colors.white30,
      size: size,
    );
    if (!animate || !earned) return icon;
    // Each earned star pops in after the previous one.
    final delay = _stagger * (i + 1);
    final total = delay + _stagger;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (_, t, child) {
        final local = ((t - start) / (1 - start)).clamp(0.0, 1.0);
        return Transform.scale(
          scale: Curves.elasticOut.transform(local),
          child: child,
        );
      },
      child: icon,
    );
  }
}
