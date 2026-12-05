import 'package:bloxie/app.dart';
import 'package:bloxie/core/services/service_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await setupServices();
  });

  tearDown(sl.reset);

  testWidgets('home menu builds with every app-level cubit provided', (
    tester,
  ) async {
    // Arrange
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Act
    await tester.pumpWidget(const BloxieApp());
    await tester.pump(const Duration(milliseconds: 500));

    // Assert
    expect(tester.takeException(), isNull);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('LEVELS'), findsOneWidget);
    for (final label in ['Daily', 'Themes', 'Stats', 'Settings']) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
