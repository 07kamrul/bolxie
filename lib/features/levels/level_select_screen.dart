import 'dart:async';

import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/core/theme/breakpoints.dart';
import 'package:bloxie/features/common/gradient_scaffold.dart';
import 'package:bloxie/features/common/snack.dart';
import 'package:bloxie/features/game_screen/game_screen.dart';
import 'package:bloxie/features/levels/bloc/level_progress_cubit.dart';
import 'package:bloxie/features/levels/level_goal_style.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/levels/levels_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Level map: worlds with star totals, the current level highlighted and
/// scrolled into view.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final GlobalKey _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _scrollToCurrent() {
    final ctx = _currentKey.currentContext;
    if (ctx == null || !mounted) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.4,
      duration: _scrollDuration,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openLevel(LevelSpec spec) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => GameScreen.level(spec)),
    );
    if (mounted) _scrollToCurrent();
  }

  void _explainLocked(LevelSpec spec) {
    showSnack(context, 'Beat level ${spec.id - 1} to unlock level ${spec.id}');
  }

  /// Auto-scroll to the current level.
  static const Duration _scrollDuration = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<LevelProgressCubit>().state;
    final size = MediaQuery.sizeOf(context);
    final tile = Breakpoints.isWide(size) ? 84.0 : 64.0;
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(progress: progress),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      children: [
                        for (
                          var world = 1;
                          world <= LevelConstants.worldCount;
                          world++
                        ) ...[
                          _WorldHeader(world: world, progress: progress),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final spec in LevelsCatalog.inWorld(world))
                                _LevelTile(
                                  key: spec.id == progress.currentLevel
                                      ? _currentKey
                                      : null,
                                  spec: spec,
                                  unlocked: progress.isUnlocked(spec.id),
                                  isCurrent: spec.id == progress.currentLevel,
                                  stars: progress.starsFor(spec.id),
                                  size: tile,
                                  onTap: progress.isUnlocked(spec.id)
                                      ? () => unawaited(_openLevel(spec))
                                      : () => _explainLocked(spec),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.progress});

  final LevelProgressState progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          BackButton(onPressed: () => Navigator.of(context).pop()),
          const Expanded(
            child: Text(
              'LEVELS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
          Semantics(
            label: '${progress.totalStars} of ${progress.maxTotalStars} stars',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
                const SizedBox(width: 2),
                Text(
                  '${progress.totalStars}/${progress.maxTotalStars}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorldHeader extends StatelessWidget {
  const _WorldHeader({required this.world, required this.progress});

  final int world;
  final LevelProgressState progress;

  @override
  Widget build(BuildContext context) {
    final earned = progress.starsInWorld(world);
    final max = progress.maxStarsInWorld(world);
    final isComplete = progress.isWorldComplete(world);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'WORLD $world · ${LevelsCatalog.worldName(world)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Colors.white70,
                  ),
                ),
              ),
              if (isComplete)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.verified_rounded,
                    size: 18,
                    color: AppColors.gold,
                  ),
                ),
              const Icon(Icons.star_rounded, size: 16, color: AppColors.gold),
              Text(
                ' $earned/$max',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : earned / max,
              minHeight: 4,
              color: AppColors.gold,
              backgroundColor: Colors.white12,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.spec,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.size,
    required this.onTap,
    super.key,
  });

  final LevelSpec spec;
  final bool unlocked;
  final bool isCurrent;
  final int stars;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = LevelGoalStyle.color(spec.goal.type);
    final content = unlocked
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LevelGoalStyle.icon(spec.goal.type),
                    size: size * 0.18,
                    color: accent,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${spec.id}',
                    style: TextStyle(
                      fontSize: size * 0.3,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < LevelConstants.maxStars; i++)
                    Icon(
                      Icons.star_rounded,
                      size: size * 0.2,
                      color: i < stars ? AppColors.gold : Colors.white24,
                    ),
                ],
              ),
            ],
          )
        : Icon(Icons.lock_rounded, size: size * 0.3, color: Colors.white24);
    return Semantics(
      button: true,
      label: unlocked
          ? 'Level ${spec.id}, ${spec.goalText}, $stars stars'
                '${isCurrent ? ', next to play' : ''}'
          : 'Level ${spec.id} locked',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isCurrent
                ? accent.withValues(alpha: 0.25)
                : unlocked
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent ? accent : Colors.white24,
              width: isCurrent ? 2.5 : 1,
            ),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.5),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Center(child: content),
        ),
      ),
    );
  }
}
