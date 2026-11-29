import 'package:flutter/foundation.dart';

/// A celebratory callout. Higher [tier] means a bigger reaction.
@immutable
class PraiseTier {
  const PraiseTier(this.text, this.tier);

  final String text;
  final int tier;
}

/// Picks the praise for a clearing move from lines cleared and combo length.
abstract final class Praise {
  static const _tiers = [
    PraiseTier('GOOD!', 0),
    PraiseTier('GREAT!', 1),
    PraiseTier('AMAZING!', 2),
    PraiseTier('UNBELIEVABLE!', 3),
  ];

  static const int _goodCombo = 3;
  static const int _amazingCombo = 6;
  static const int _unbelievableCombo = 8;

  static PraiseTier? forClear({required int lines, required int combo}) {
    final lineTier = switch (lines) {
      <= 1 => -1,
      2 => 1,
      3 => 2,
      _ => 3,
    };
    final comboTier = combo >= _unbelievableCombo
        ? 3
        : combo >= _amazingCombo
        ? 2
        : combo >= _goodCombo
        ? 0
        : -1;
    final tier = lineTier > comboTier ? lineTier : comboTier;
    return tier < 0 ? null : _tiers[tier];
  }
}
