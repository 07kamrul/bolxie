import 'package:bloxie/core/constants/economy_constants.dart';
import 'package:bloxie/core/constants/level_constants.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/levels/levels_catalog.dart';
import 'package:bloxie/services/storage/prefs_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LevelProgressState extends Equatable {
  const LevelProgressState({
    required this.highestUnlocked,
    required this.stars,
  });

  final int highestUnlocked;
  final Map<int, int> stars;

  bool isUnlocked(int levelId) => levelId <= highestUnlocked;

  int starsFor(int levelId) => stars[levelId] ?? 0;

  /// The level the player should play next: the furthest unlocked one.
  int get currentLevel => highestUnlocked.clamp(1, LevelsCatalog.count);

  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  int get maxTotalStars => LevelsCatalog.count * LevelConstants.maxStars;

  int starsInWorld(int world) =>
      LevelsCatalog.inWorld(world).fold(0, (sum, l) => sum + starsFor(l.id));

  int maxStarsInWorld(int world) =>
      LevelsCatalog.inWorld(world).length * LevelConstants.maxStars;

  /// True once every level of [world] has been won at least once.
  bool isWorldComplete(int world) =>
      LevelsCatalog.inWorld(world).every((l) => starsFor(l.id) > 0);

  @override
  List<Object?> get props => [highestUnlocked, stars];
}

/// Outcome of recording a level win.
class LevelCompletion extends Equatable {
  const LevelCompletion({
    required this.previousBest,
    required this.coinsAwarded,
    required this.worldCompleted,
  });

  static const none = LevelCompletion(
    previousBest: 0,
    coinsAwarded: 0,
    worldCompleted: false,
  );

  final int previousBest;

  /// Coins for newly earned stars only, so replays cannot farm coins.
  final int coinsAwarded;

  /// True when this win finished the level's world for the first time.
  final bool worldCompleted;

  bool isNewBest(int stars) => stars > previousBest;

  @override
  List<Object?> get props => [previousBest, coinsAwarded, worldCompleted];
}

/// Persists level unlocks and best star counts.
class LevelProgressCubit extends Cubit<LevelProgressState> {
  LevelProgressCubit(this._prefs)
    : super(
        LevelProgressState(
          // A corrupted or stale stored value never locks out level 1 or
          // points past the catalog.
          highestUnlocked: _prefs.highestUnlockedLevel.clamp(
            1,
            LevelsCatalog.count,
          ),
          stars: _prefs.levelStars,
        ),
      );

  final PrefsRepository _prefs;

  /// Coins for reaching [stars] (cumulative, see [EconomyConstants]).
  static int _coinsFor(int stars) =>
      stars <= 0 ? 0 : EconomyConstants.levelStarCoins[(stars - 1).clamp(0, 2)];

  /// Records a won level: unlocks the next one, keeps the best star count
  /// and pays coins only for stars beyond the previous best.
  Future<LevelCompletion> completeLevel(LevelResult result) async {
    if (!result.won) return LevelCompletion.none;
    final world = LevelsCatalog.byId(result.levelId).world;
    final wasWorldComplete = state.isWorldComplete(world);
    final previousBest = state.starsFor(result.levelId);
    final improved = result.stars > previousBest;
    final nextStars = Map<int, int>.of(state.stars);
    if (improved) nextStars[result.levelId] = result.stars;
    final nextUnlocked = (result.levelId + 1).clamp(1, LevelsCatalog.count);
    final unlocked = nextUnlocked > state.highestUnlocked
        ? nextUnlocked
        : state.highestUnlocked;
    final next = LevelProgressState(
      highestUnlocked: unlocked,
      stars: Map.unmodifiable(nextStars),
    );
    emit(next);
    await _prefs.setHighestUnlockedLevel(unlocked);
    if (improved) await _prefs.setLevelStars(nextStars);
    return LevelCompletion(
      previousBest: previousBest,
      coinsAwarded: improved
          ? _coinsFor(result.stars) - _coinsFor(previousBest)
          : 0,
      worldCompleted: !wasWorldComplete && next.isWorldComplete(world),
    );
  }
}
