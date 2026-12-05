abstract final class IapConfig {
  /// Non-consumable product id; must match the Play Console / App Store entry.
  static const String removeAdsId = 'remove_ads';

  /// How long a restore may stay busy before the spinner is released;
  /// stores emit nothing when there is nothing to restore.
  static const Duration restoreTimeout = Duration(seconds: 8);
}
