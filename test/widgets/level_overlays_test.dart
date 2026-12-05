import 'package:bloxie/features/levels/level_goal_chip.dart';
import 'package:bloxie/features/levels/level_overlays.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:bloxie/game/levels/levels_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _sizes = [
  Size(320, 480),
  Size(390, 844),
  Size(844, 340),
  Size(1024, 768),
];

const _won = LevelResult(
  levelId: 1,
  won: true,
  stars: 2,
  score: 480,
  linesCleared: 5,
  movesUsed: 9,
);

const _lost = LevelResult(
  levelId: 12,
  won: false,
  stars: 0,
  score: 300,
  linesCleared: 9,
  movesUsed: 15,
  goalProgress: 9,
  goalTarget: 12,
  failReason: LevelFailReason.outOfMoves,
);

Future<void> _pump(WidgetTester tester, Size size, Widget child) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  group('level overlays fit every size', () {
    for (final size in _sizes) {
      testWidgets('intro at $size', (tester) async {
        await _pump(
          tester,
          size,
          LevelIntroOverlay(
            spec: LevelsCatalog.byId(31),
            onStart: () {},
            bestStars: 2,
            showTip: true,
          ),
        );
        expect(find.text('START'), findsOneWidget);
      });

      testWidgets('complete at $size', (tester) async {
        await _pump(
          tester,
          size,
          LevelCompleteOverlay(
            result: _won,
            coinsEarned: 20,
            isNewBest: true,
            worldCompleted: true,
            hasNextLevel: true,
            isBusy: false,
            onNext: () {},
            onReplay: () {},
            onLevels: () {},
          ),
        );
        expect(find.text('LEVEL CLEAR!'), findsOneWidget);
      });

      testWidgets('failed at $size', (tester) async {
        await _pump(
          tester,
          size,
          LevelFailedOverlay(
            result: _lost,
            canRevive: true,
            canAddMoves: true,
            onAddMoves: () {},
            isBusy: false,
            onRevive: () {},
            onRetry: () {},
            onLevels: () {},
          ),
        );
        expect(find.text('OUT OF MOVES'), findsOneWidget);
      });
    }
  });

  testWidgets('failed overlay says so close at 75% progress', (tester) async {
    await _pump(
      tester,
      _sizes[1],
      LevelFailedOverlay(
        result: _lost,
        canRevive: false,
        isBusy: false,
        onRevive: () {},
        onRetry: () {},
        onLevels: () {},
      ),
    );
    expect(find.textContaining('so close'), findsOneWidget);
    expect(find.textContaining('+5 MOVES'), findsNothing);
  });

  testWidgets('complete overlay hides coins on a replay with no gain', (
    tester,
  ) async {
    await _pump(
      tester,
      _sizes[1],
      LevelCompleteOverlay(
        result: _won,
        coinsEarned: 0,
        isNewBest: false,
        hasNextLevel: false,
        isBusy: false,
        onNext: () {},
        onReplay: () {},
        onLevels: () {},
      ),
    );
    expect(find.text('+0'), findsNothing);
    expect(find.text('NEXT LEVEL'), findsNothing);
    expect(find.text('TRY FOR 3★'), findsOneWidget);
  });

  testWidgets('goal chip shows progress and warns on low moves', (
    tester,
  ) async {
    await _pump(
      tester,
      _sizes[1],
      const LevelGoalChip(
        goal: LevelGoal.clearLines(12),
        progress: 7,
        movesLeft: 2,
      ),
    );
    expect(find.text('7/12'), findsOneWidget);
    expect(find.text('2 MOVES'), findsOneWidget);
  });
}
