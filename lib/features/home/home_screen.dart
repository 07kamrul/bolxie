import 'dart:async';

import 'package:bloxie/core/services/service_locator.dart';
import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/core/theme/breakpoints.dart';
import 'package:bloxie/features/common/brand_logo.dart';
import 'package:bloxie/features/common/coin_chip.dart';
import 'package:bloxie/features/common/gradient_scaffold.dart';
import 'package:bloxie/features/common/pressable_scale.dart';
import 'package:bloxie/features/daily_reward/bloc/daily_reward_cubit.dart';
import 'package:bloxie/features/daily_reward/daily_reward_sheet.dart';
import 'package:bloxie/features/game_screen/game_screen.dart';
import 'package:bloxie/features/levels/bloc/level_progress_cubit.dart';
import 'package:bloxie/features/levels/level_select_screen.dart';
import 'package:bloxie/features/settings/settings_screen.dart';
import 'package:bloxie/features/shop/shop_screen.dart';
import 'package:bloxie/features/stats/bloc/stats_cubit.dart';
import 'package:bloxie/features/stats/stats_screen.dart';
import 'package:bloxie/services/audio/audio_service.dart';
import 'package:bloxie/services/storage/prefs_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Tap feedback shared by the main menu buttons.
void _playTap() => unawaited(sl<AudioService>().play(Sfx.tap));

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A new day may have started while the app was in the background.
    if (state == AppLifecycleState.resumed) sl<DailyRewardCubit>().refresh();
  }

  /// Pushes [screen] and refreshes on return, since a game may have been
  /// saved or finished meanwhile.
  Future<void> _push(Widget screen) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _newGame() async {
    await sl<PrefsRepository>().clearSavedGame();
    await _push(const GameScreen());
  }

  @override
  Widget build(BuildContext context) {
    final best = context.select<StatsCubit, int>((c) => c.state.bestScore);
    return GradientScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final isWide = Breakpoints.isWide(size);
          final isCompact = Breakpoints.isCompactHeight(size) && !isWide;
          final title = _Title(best: best, isCompact: isCompact || isWide);
          final menu = _Menu(
            hasSavedGame: sl<PrefsRepository>().savedGame != null,
            onContinue: () => _push(const GameScreen(resume: true)),
            onPlay: _newGame,
            onLevels: () => _push(const LevelSelectScreen()),
            onPush: _push,
          );
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: CoinChip(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 80,
                        maxWidth: isWide ? 900 : 480,
                      ),
                      child: Center(
                        child: isWide
                            ? Row(
                                children: [
                                  Expanded(child: Center(child: title)),
                                  Expanded(child: Center(child: menu)),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  title,
                                  SizedBox(height: isCompact ? 16 : 48),
                                  menu,
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.best, required this.isCompact});

  final int best;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandLogo(size: isCompact ? 88 : 128),
        const SizedBox(height: 12),
        ShaderMask(
          shaderCallback: AppColors.brand.createShader,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'BLOXIE',
              style: TextStyle(
                fontSize: isCompact ? 44 : 64,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'BEST  $best',
          style: const TextStyle(fontSize: 18, letterSpacing: 2),
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.hasSavedGame,
    required this.onContinue,
    required this.onPlay,
    required this.onLevels,
    required this.onPush,
  });

  final bool hasSavedGame;
  final Future<void> Function() onContinue;
  final Future<void> Function() onPlay;
  final Future<void> Function() onLevels;
  final Future<void> Function(Widget screen) onPush;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasSavedGame) ...[
          PressableScale(
            onPressDown: _playTap,
            child: FilledButton.icon(
              onPressed: onContinue,
              icon: const Icon(Icons.play_arrow_rounded, size: 30),
              label: const Text('CONTINUE'),
            ),
          ),
          const SizedBox(height: 12),
          PressableScale(
            onPressDown: _playTap,
            child: FilledButton.tonalIcon(
              onPressed: onPlay,
              icon: const Icon(Icons.add_rounded, size: 26),
              label: const Text('NEW GAME'),
            ),
          ),
        ] else
          PressableScale(
            onPressDown: _playTap,
            child: FilledButton.icon(
              onPressed: onPlay,
              icon: const Icon(Icons.play_arrow_rounded, size: 30),
              label: const Text('PLAY'),
            ),
          ),
        const SizedBox(height: 12),
        PressableScale(
          onPressDown: _playTap,
          child: FilledButton.tonalIcon(
            onPressed: onLevels,
            icon: const Icon(Icons.grid_view_rounded, size: 26),
            label: BlocBuilder<LevelProgressCubit, LevelProgressState>(
              builder: (_, p) => Text(
                p.totalStars == 0 ? 'LEVELS' : 'LEVEL ${p.currentLevel}',
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 20,
          runSpacing: 16,
          children: [
            BlocBuilder<DailyRewardCubit, DailyRewardState>(
              builder: (context, s) => _RoundButton(
                icon: Icons.card_giftcard,
                label: 'Daily',
                showBadge: s.canClaim,
                onTap: () => showDailyRewardSheet(context),
              ),
            ),
            _RoundButton(
              icon: Icons.palette,
              label: 'Themes',
              onTap: () => onPush(const ShopScreen()),
            ),
            _RoundButton(
              icon: Icons.bar_chart_rounded,
              label: 'Stats',
              onTap: () => onPush(const StatsScreen()),
            ),
            _RoundButton(
              icon: Icons.settings,
              label: 'Settings',
              onTap: () => onPush(const SettingsScreen()),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Badge(
          isLabelVisible: showBadge,
          smallSize: 12,
          child: PressableScale(
            onPressDown: _playTap,
            child: IconButton.filledTonal(
              onPressed: onTap,
              iconSize: 28,
              icon: Icon(icon),
              tooltip: label,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: AppTypography.caption)),
      ],
    );
  }
}
