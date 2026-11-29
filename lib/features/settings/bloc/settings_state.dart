part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.soundOn,
    required this.hapticsOn,
    this.reduceMotion = false,
    this.musicOn = false,
    this.colorBlindMode = false,
  });

  final bool soundOn;
  final bool hapticsOn;
  final bool reduceMotion;
  final bool musicOn;

  /// Draws a distinct pattern on each block colour.
  final bool colorBlindMode;

  SettingsState copyWith({
    bool? soundOn,
    bool? hapticsOn,
    bool? reduceMotion,
    bool? musicOn,
    bool? colorBlindMode,
  }) => SettingsState(
    soundOn: soundOn ?? this.soundOn,
    hapticsOn: hapticsOn ?? this.hapticsOn,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    musicOn: musicOn ?? this.musicOn,
    colorBlindMode: colorBlindMode ?? this.colorBlindMode,
  );

  @override
  List<Object?> get props => [
    soundOn,
    hapticsOn,
    reduceMotion,
    musicOn,
    colorBlindMode,
  ];
}
