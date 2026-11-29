import 'package:bloxie/features/game_screen/game_over_overlay.dart';
import 'package:bloxie/features/game_screen/pause_overlay.dart';
import 'package:bloxie/features/settings/bloc/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/prefs.dart';

const _sizes = <String, Size>{
  'small phone': Size(320, 568),
  'phone': Size(390, 844),
  'itch.io web': Size(480, 854),
  'phone landscape': Size(844, 390),
  'tablet': Size(768, 1024),
  'desktop': Size(1280, 800),
};

const _textScales = [1.0, 1.3];

void main() {
  for (final entry in _sizes.entries) {
    for (final scale in _textScales) {
      final label = '${entry.key} @ ${scale}x text';

      Future<void> pump(WidgetTester tester, Widget child) async {
        tester.view
          ..physicalSize = entry.value
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, w) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: w!,
            ),
            home: Scaffold(body: child),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
      }

      testWidgets('pause overlay fits: $label', (tester) async {
        final settings = SettingsCubit(await makePrefs());
        addTearDown(settings.close);
        await pump(
          tester,
          BlocProvider.value(
            value: settings,
            child: PauseOverlay(
              onResume: () {},
              onRestart: () {},
              onHome: () {},
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('PAUSED'), findsOneWidget);
      });

      testWidgets('new-best game over with confetti fits: $label', (
        tester,
      ) async {
        await pump(
          tester,
          GameOverOverlay(
            score: 98765,
            bestScore: 98765,
            isNewBest: true,
            coinsEarned: 99,
            canRevive: true,
            isBusy: false,
            onRevive: () {},
            onPlayAgain: () {},
            onHome: () {},
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('NEW BEST!'), findsOneWidget);
      });
    }
  }
}
