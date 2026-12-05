import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/features/levels/level_goal_style.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:material_ui/material_ui.dart';

/// HUD goal readout: icon, "7 / 12" progress bar and a moves counter that
/// turns red when few moves remain.
class LevelGoalChip extends StatelessWidget {
  const LevelGoalChip({
    required this.goal,
    required this.progress,
    required this.movesLeft,
    super.key,
  });

  final LevelGoal goal;
  final int progress;
  final int? movesLeft;

  bool get _isLowOnMoves =>
      movesLeft != null && movesLeft! <= LevelConstants.lowMovesWarning;

  /// Goal progress bar tween.
  static const Duration _progressTween = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final accent = LevelGoalStyle.color(goal.type);
    final fraction = goal.target <= 0
        ? 0.0
        : (progress / goal.target).clamp(0.0, 1.0);
    final moves = movesLeft;
    return Semantics(
      liveRegion: true,
      label:
          'Goal $progress of ${goal.target}'
          '${moves == null ? '' : ', $moves moves left'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LevelGoalStyle.icon(goal.type), size: 16, color: accent),
          const SizedBox(width: 6),
          SizedBox(
            width: 72,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fraction),
                duration: _progressTween,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: accent,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$progress/${goal.target}',
            style: const TextStyle(
              fontSize: AppTypography.caption,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (moves != null) ...[
            const SizedBox(width: 10),
            _MovesBadge(moves: moves, isLow: _isLowOnMoves),
          ],
        ],
      ),
    );
  }
}

class _MovesBadge extends StatelessWidget {
  const _MovesBadge({required this.moves, required this.isLow});

  final int moves;
  final bool isLow;

  /// Badge color change when moves run low.
  static const Duration _colorShift = Duration(milliseconds: 200);

  /// Scale bump each time a move is spent.
  static const Duration _bump = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {
    final badge = AnimatedContainer(
      duration: _colorShift,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: isLow ? AppColors.danger : Colors.white12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$moves MOVES',
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    if (!isLow) return badge;
    // Re-keyed per move so the pulse replays on every remaining move.
    return TweenAnimationBuilder<double>(
      key: ValueKey(moves),
      tween: Tween(begin: 1.25, end: 1),
      duration: _bump,
      curve: Curves.easeOutBack,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: badge,
    );
  }
}
