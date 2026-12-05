import 'dart:async';

import 'package:bloxie/core/constants/economy_constants.dart';
import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/core/constants/review_config.dart';
import 'package:bloxie/core/services/service_locator.dart';
import 'package:bloxie/core/theme/skins.dart';
import 'package:bloxie/features/common/constrained_content.dart';
import 'package:bloxie/features/common/reward_labels.dart';
import 'package:bloxie/features/common/snack.dart';
import 'package:bloxie/features/game_screen/game_hud.dart';
import 'package:bloxie/features/game_screen/game_over_overlay.dart';
import 'package:bloxie/features/game_screen/pause_overlay.dart';
import 'package:bloxie/features/game_screen/tutorial_overlay.dart';
import 'package:bloxie/features/levels/bloc/level_progress_cubit.dart';
import 'package:bloxie/features/levels/level_overlays.dart';
import 'package:bloxie/features/settings/bloc/settings_cubit.dart';
import 'package:bloxie/features/shop/bloc/shop_cubit.dart';
import 'package:bloxie/features/stats/bloc/stats_cubit.dart';
import 'package:bloxie/features/wallet/bloc/wallet_cubit.dart';
import 'package:bloxie/game/block_game.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/levels/levels_catalog.dart';
import 'package:bloxie/game/logic/game_session.dart';
import 'package:bloxie/game/logic/game_snapshot.dart';
import 'package:bloxie/services/ads/ad_service.dart';
import 'package:bloxie/services/analytics/analytics_service.dart';
import 'package:bloxie/services/audio/audio_service.dart';
import 'package:bloxie/services/audio/haptics_service.dart';
import 'package:bloxie/services/review/review_prompt_policy.dart';
import 'package:bloxie/services/review/review_service.dart';
import 'package:bloxie/services/storage/prefs_repository.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({this.level, this.resume = false, super.key});

  /// Level mode: goals, move limits and prefills come from [spec].
  const GameScreen.level(LevelSpec spec, {super.key})
    : level = spec,
      resume = false;

  final LevelSpec? level;

  /// Classic mode: continue the saved game if one exists.
  final bool resume;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final BlockGame _game;
  late int _bestAtStart;
  late DateTime _startedAt;

  GameState? _over;
  LevelResult? _levelResult;
  LevelCompletion _completion = LevelCompletion.none;
  bool _isPaused = false;
  bool _isBusy = false;
  bool _isFinalized = false;

  /// Level mode: stats are recorded once per run, even across revives.
  bool _levelStatsRecorded = false;
  bool _showTutorial = false;
  bool _showIntro = false;

  final ValueNotifier<bool> _hintReady = ValueNotifier(true);
  Timer? _hintTimer;

  /// Keeps the HUD aligned with the board on wide windows.
  static const double _hudMaxWidth = 720;

  bool get _isLevelMode => widget.level != null;

  GameState? _loadSavedGame() {
    final prefs = sl<PrefsRepository>();
    final raw = prefs.savedGame;
    if (raw == null) return null;
    final state = GameSnapshot.decode(raw);
    // A save that no longer validates is dropped rather than crashing.
    if (state == null) unawaited(prefs.clearSavedGame());
    return state;
  }

  void _persist(GameState state) {
    final prefs = sl<PrefsRepository>();
    unawaited(
      GameSnapshot.shouldSave(state)
          ? prefs.setSavedGame(GameSnapshot.encode(state))
          : prefs.clearSavedGame(),
    );
  }

  bool get _isPlaying =>
      _over == null &&
      _levelResult == null &&
      !_showTutorial &&
      !_showIntro &&
      !_isBusy;

  /// Desktop and web keys: Esc pause, Z undo, H hint, R restart.
  Map<ShortcutActivator, VoidCallback> get _shortcuts => {
    const SingleActivator(LogicalKeyboardKey.escape): () {
      if (_isPaused) {
        _resume();
      } else if (_isPlaying) {
        _pause();
      }
    },
    const SingleActivator(LogicalKeyboardKey.keyZ): () {
      if (_isPlaying && !_isPaused) unawaited(_undo());
    },
    const SingleActivator(LogicalKeyboardKey.keyH): () {
      if (_isPlaying && !_isPaused) _hint();
    },
    const SingleActivator(LogicalKeyboardKey.keyR): () {
      if (_over != null && !_isBusy) unawaited(_playAgain());
    },
  };

  void _hint() {
    if (!_hintReady.value) return;
    if (!_game.showHint()) {
      showSnack(context, 'No moves left to suggest');
      return;
    }
    unawaited(sl<HapticsService>().light());
    _hintReady.value = false;
    _hintTimer?.cancel();
    _hintTimer = Timer(
      const Duration(seconds: GameConstants.hintCooldownSeconds),
      () => _hintReady.value = true,
    );
  }

  @override
  void initState() {
    super.initState();
    final skin = Skins.byId(sl<ShopCubit>().state.selectedId);
    final level = widget.level;
    if (level != null) {
      _game = BlockGame.level(
        level: level,
        skin: skin,
        audio: sl<AudioService>(),
        haptics: sl<HapticsService>(),
        onLevelEnd: _handleLevelEnd,
        reduceMotion: sl<SettingsCubit>().state.reduceMotion,
        colorBlindMode: sl<SettingsCubit>().state.colorBlindMode,
      );
      _showIntro = true;
      // Hold the engine until the intro card's START button is pressed.
      _game.pauseGame();
    } else {
      _game = BlockGame(
        resumeFrom: widget.resume ? _loadSavedGame() : null,
        onStateCommitted: _persist,
        skin: skin,
        audio: sl<AudioService>(),
        haptics: sl<HapticsService>(),
        onGameOver: _handleGameOver,
        reduceMotion: sl<SettingsCubit>().state.reduceMotion,
        colorBlindMode: sl<SettingsCubit>().state.colorBlindMode,
      );
    }
    _showTutorial = !sl<PrefsRepository>().tutorialSeen;
    unawaited(
      sl<AudioService>().syncMusic(
        shouldPlay: sl<SettingsCubit>().state.musicOn,
      ),
    );
    WidgetsBinding.instance.addObserver(this);
    _beginRun();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(sl<AudioService>().resumeMusic());
    } else if (state == AppLifecycleState.paused) {
      unawaited(sl<AudioService>().pauseMusic());
    }
    // Never let the game run (or a timer tick) while the app is hidden.
    final isHidden =
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden;
    if (isHidden &&
        !_isPaused &&
        _over == null &&
        _levelResult == null &&
        !_isBusy &&
        !_showTutorial &&
        !_showIntro) {
      _pause();
    }
  }

  void _dismissTutorial() {
    unawaited(sl<PrefsRepository>().setTutorialSeen(true));
    setState(() => _showTutorial = false);
    // Guided first move: show the best spot; it hides on the first drag.
    if (!_isLevelMode) _game.showHint();
  }

  void _beginRun() {
    _startedAt = DateTime.now();
    _bestAtStart = sl<StatsCubit>().state.bestScore;
    _isFinalized = false;
    _levelStatsRecorded = false;
    unawaited(sl<AnalyticsService>().gameStart());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hintTimer?.cancel();
    _hintReady.dispose();
    unawaited(sl<AudioService>().syncMusic(shouldPlay: false));
    // Leaving while the game-over overlay is up still counts the game.
    if (_over != null) unawaited(_finalize());
    super.dispose();
  }

  void _handleGameOver(GameState state) {
    if (!mounted) return;
    unawaited(sl<PrefsRepository>().clearSavedGame());
    sl<AdService>().recordGameOver();
    if (state.score > _bestAtStart) {
      unawaited(sl<AudioService>().play(Sfx.best));
    }
    unawaited(
      sl<AnalyticsService>().gameOver(
        score: state.score,
        durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
      ),
    );
    setState(() => _over = state);
    _maybeRequestReview(isNewBest: state.score > _bestAtStart);
  }

  /// Asks for a store rating after a positive moment, rarely (see policy).
  void _maybeRequestReview({required bool isNewBest}) {
    final policy = sl<ReviewPromptPolicy>();
    final now = DateTime.now();
    if (!policy.shouldPrompt(
      isNewBest: isNewBest,
      gamesPlayed: sl<StatsCubit>().state.gamesPlayed,
      now: now,
    )) {
      return;
    }
    unawaited(policy.markPrompted(now));
    unawaited(
      Future<void>.delayed(ReviewConfig.promptDelay, () {
        if (mounted) unawaited(sl<ReviewService>().requestReview());
      }),
    );
  }

  /// Level end (win or loss). Saves progress and coins exactly once.
  /// A loss may be revived and end again; a win always ends the run.
  /// A loss may be revived or extended and end again; a win always ends it.
  Future<void> _handleLevelEnd(LevelResult result) async {
    if (!mounted) return;
    if (!_levelStatsRecorded && (result.won || !_canContinueLevel)) {
      _recordLevelStats(result);
    }
    var completion = LevelCompletion.none;
    if (result.won) {
      completion = await sl<LevelProgressCubit>().completeLevel(result);
      if (completion.coinsAwarded > 0) {
        unawaited(sl<WalletCubit>().addCoins(completion.coinsAwarded));
      }
      unawaited(sl<AudioService>().play(Sfx.best));
    }
    if (!mounted) return;
    setState(() {
      _levelResult = result;
      _completion = completion;
    });
  }

  bool get _canReviveLevel =>
      (widget.level?.reviveAllowed ?? false) &&
      _game.session.state.isGameOver &&
      !_game.session.state.reviveUsed;

  bool get _canAddMoves => _isLevelMode && _game.session.canAddMoves;

  bool get _canContinueLevel => _canReviveLevel || _canAddMoves;

  /// Level mode: rewarded "+N moves" continue after running out of moves.
  Future<void> _addMoves() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final earned = await sl<AdService>().showRewarded(AdPlacement.extraMoves);
    if (!mounted) return;
    if (earned && _game.addMoves()) {
      setState(() {
        _levelResult = null;
        _isBusy = false;
      });
      return;
    }
    setState(() => _isBusy = false);
    showSnack(
      context,
      RewardLabels.unavailable(
        sl<AdService>().cooldownRemaining(AdPlacement.extraMoves),
      ),
    );
  }

  void _recordLevelStats(LevelResult result) {
    _levelStatsRecorded = true;
    unawaited(
      sl<StatsCubit>().recordGame(
        score: result.score,
        lines: result.linesCleared,
      ),
    );
  }

  /// Records stats and coins exactly once per run, after any revive.
  /// Classic mode only; level mode saves inside [_handleLevelEnd].
  Future<void> _finalize() async {
    final over = _over;
    if (_isFinalized || over == null || _isLevelMode) return;
    _isFinalized = true;
    await sl<StatsCubit>().recordGame(
      score: over.score,
      lines: over.linesCleared,
    );
    await sl<WalletCubit>().addCoins(
      over.score ~/ EconomyConstants.scorePerCoin,
    );
  }

  Future<void> _undo() async {
    if (_isBusy || !_game.canUndo.value) return;
    _game.pauseGame();
    setState(() => _isBusy = true);
    final earned = await sl<AdService>().showRewarded(AdPlacement.undo);
    if (!mounted) return;
    _game.resumeGame();
    if (earned) {
      _game.undo();
    } else {
      showSnack(
        context,
        RewardLabels.unavailable(
          sl<AdService>().cooldownRemaining(AdPlacement.undo),
        ),
      );
    }
    setState(() => _isBusy = false);
  }

  Future<void> _revive() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final earned = await sl<AdService>().showRewarded(AdPlacement.revive);
    if (!mounted) return;
    if (earned && _game.revive()) {
      setState(() {
        _over = null;
        _levelResult = null;
        _isBusy = false;
      });
      return;
    }
    setState(() => _isBusy = false);
    showSnack(
      context,
      RewardLabels.unavailable(
        sl<AdService>().cooldownRemaining(AdPlacement.revive),
      ),
    );
  }

  /// Records a pending level loss the player chose not to revive.
  void _flushLevelLoss() {
    final r = _levelResult;
    if (_isLevelMode && r != null && !r.won && !_levelStatsRecorded) {
      _recordLevelStats(r);
    }
  }

  /// Classic: new endless run. Level mode: retry the same level.
  Future<void> _playAgain() async {
    _flushLevelLoss();
    await _finalize();
    setState(() => _isBusy = true);
    if (!_isLevelMode) {
      // Interstitials only appear here, between games, never mid-play.
      await sl<AdService>().maybeShowInterstitial();
      if (!mounted) return;
    }
    unawaited(sl<PrefsRepository>().clearSavedGame());
    _game.restart();
    _beginRun();
    setState(() {
      _over = null;
      _levelResult = null;
      _completion = LevelCompletion.none;
      _isPaused = false;
      _isBusy = false;
    });
  }

  /// Pops this screen and opens the next level (level mode, win only).
  void _nextLevel() {
    final next = widget.level!.id + 1;
    if (next > LevelsCatalog.count) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen.level(LevelsCatalog.byId(next)),
      ),
    );
  }

  Future<void> _goHome() async {
    _flushLevelLoss();
    if (_isLevelMode) {
      Navigator.of(context).pop();
      return;
    }
    await _finalize();
    if (_over != null) {
      setState(() => _isBusy = true);
      await sl<AdService>().maybeShowInterstitial();
    }
    if (mounted) Navigator.of(context).pop();
  }

  void _startLevel() {
    _game.resumeGame();
    setState(() => _showIntro = false);
  }

  void _pause() {
    _game.pauseGame();
    setState(() => _isPaused = true);
  }

  void _resume() {
    _game.resumeGame();
    setState(() => _isPaused = false);
  }

  @override
  Widget build(BuildContext context) {
    final skin = _game.skin;
    final over = _over;
    final levelResult = _levelResult;
    final level = widget.level;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (over != null || levelResult != null) {
          unawaited(_goHome());
        } else if (!_isPaused) {
          _pause();
        }
      },
      child: BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (a, b) => a.musicOn != b.musicOn,
        listener: (_, s) =>
            unawaited(sl<AudioService>().syncMusic(shouldPlay: s.musicOn)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [skin.bgTop, skin.bgBottom],
            ),
          ),
          child: CallbackShortcuts(
            bindings: _shortcuts,
            child: Focus(
              autofocus: true,
              child: Scaffold(
                body: SafeArea(
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          ConstrainedContent(
                            maxWidth: _hudMaxWidth,
                            child: GameHud(
                              game: _game,
                              bestScore: _bestAtStart,
                              onPause: _pause,
                              onUndo: _undo,
                              onHint: _hint,
                              hintReady: _hintReady,
                              goal: level?.goal,
                              showUndo: level?.undoAllowed ?? true,
                            ),
                          ),
                          Expanded(
                            child: RepaintBoundary(
                              child: GameWidget<BlockGame>(game: _game),
                            ),
                          ),
                        ],
                      ),
                      if (_showTutorial)
                        Positioned.fill(
                          child: TutorialOverlay(onDone: _dismissTutorial),
                        ),
                      if (_showIntro && level != null)
                        Positioned.fill(
                          child: LevelIntroOverlay(
                            spec: level,
                            onStart: _startLevel,
                            bestStars: sl<LevelProgressCubit>().state.starsFor(
                              level.id,
                            ),
                            showTip: LevelsCatalog.introducesGoal(level),
                          ),
                        ),
                      if (_isPaused)
                        Positioned.fill(
                          child: PauseOverlay(
                            onResume: _resume,
                            onRestart: () => unawaited(_playAgain()),
                            onHome: () => unawaited(_goHome()),
                            homeLabel: _isLevelMode ? 'LEVELS' : 'HOME',
                          ),
                        ),
                      if (levelResult != null && level != null)
                        Positioned.fill(
                          child: levelResult.won
                              ? LevelCompleteOverlay(
                                  result: levelResult,
                                  coinsEarned: _completion.coinsAwarded,
                                  isNewBest: _completion.isNewBest(
                                    levelResult.stars,
                                  ),
                                  worldCompleted: _completion.worldCompleted,
                                  animate:
                                      !sl<SettingsCubit>().state.reduceMotion,
                                  hasNextLevel:
                                      levelResult.levelId < LevelsCatalog.count,
                                  isBusy: _isBusy,
                                  onNext: _nextLevel,
                                  onReplay: () => unawaited(_playAgain()),
                                  onLevels: () => unawaited(_goHome()),
                                )
                              : LevelFailedOverlay(
                                  result: levelResult,
                                  canRevive: _canReviveLevel,
                                  canAddMoves: _canAddMoves,
                                  onAddMoves: () => unawaited(_addMoves()),
                                  isBusy: _isBusy,
                                  onRevive: () => unawaited(_revive()),
                                  onRetry: () => unawaited(_playAgain()),
                                  onLevels: () => unawaited(_goHome()),
                                ),
                        ),
                      if (over != null)
                        Positioned.fill(
                          child: GameOverOverlay(
                            score: over.score,
                            bestScore: over.score > _bestAtStart
                                ? over.score
                                : _bestAtStart,
                            isNewBest: over.score > _bestAtStart,
                            coinsEarned:
                                over.score ~/ EconomyConstants.scorePerCoin,
                            canRevive: !over.reviveUsed,
                            isBusy: _isBusy,
                            showConfetti:
                                !sl<SettingsCubit>().state.reduceMotion,
                            onRevive: () => unawaited(_revive()),
                            onPlayAgain: () => unawaited(_playAgain()),
                            onHome: () => unawaited(_goHome()),
                            onShare: () => unawaited(
                              sl<ShareService>().shareScore(over.score),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
