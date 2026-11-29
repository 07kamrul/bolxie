import 'package:bloxie/features/game_screen/combo_meter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('heat is zero at the first visible combo and maxes out', () {
    expect(ComboMeter.heatFor(2), 0);
    expect(ComboMeter.heatFor(5), closeTo(0.5, 1e-9));
    expect(ComboMeter.heatFor(50), 1);
    expect(ComboMeter.heatFor(0), 0);
  });

  testWidgets('shows the combo count and hides it below the threshold', (
    tester,
  ) async {
    final combo = ValueNotifier<int>(0);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ComboMeter(combo: combo)),
      ),
    );
    final opacity = find.byType(AnimatedOpacity);
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);

    combo.value = 4;
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    expect(find.text('x4'), findsOneWidget);
  });
}
