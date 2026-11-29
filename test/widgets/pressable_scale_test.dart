import 'package:bloxie/features/common/pressable_scale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('scales down while pressed, restores on release, fires once', (
    tester,
  ) async {
    var downs = 0;
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: PressableScale(
            onPressDown: () => downs++,
            child: ElevatedButton(
              onPressed: () => taps++,
              child: const Text('GO'),
            ),
          ),
        ),
      ),
    );
    double scale() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    expect(scale(), 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('GO')),
    );
    await tester.pump();
    expect(scale(), lessThan(1));
    expect(downs, 1);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1, reason: 'wrapped button still works');
  });
}
