import 'package:bloxie/services/audio/haptics_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Object?> vibrations;

  setUp(() {
    vibrations = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            vibrations.add(call.arguments);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('sends each impact strength when haptics are enabled', () async {
    final haptics = HapticsService(isEnabled: () => true);

    await haptics.light();
    await haptics.medium();
    await haptics.heavy();

    expect(vibrations, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.heavyImpact',
    ]);
  });

  test('sends nothing when haptics are disabled', () async {
    final haptics = HapticsService(isEnabled: () => false);

    await haptics.light();
    await haptics.medium();
    await haptics.heavy();

    expect(vibrations, isEmpty);
  });

  test(
    'reads the setting on every call, so toggling takes effect live',
    () async {
      var isOn = false;
      final haptics = HapticsService(isEnabled: () => isOn);

      await haptics.light();
      isOn = true;
      await haptics.light();

      expect(vibrations, ['HapticFeedbackType.lightImpact']);
    },
  );
}
