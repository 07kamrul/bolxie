import 'package:bloxie/features/game_screen/game_over_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _overlay({VoidCallback? onShare}) => MaterialApp(
  home: Scaffold(
    body: GameOverOverlay(
      score: 120,
      bestScore: 120,
      isNewBest: true,
      coinsEarned: 1,
      canRevive: false,
      isBusy: false,
      showConfetti: false,
      onRevive: () {},
      onPlayAgain: () {},
      onHome: () {},
      onShare: onShare,
    ),
  ),
);

void main() {
  testWidgets('hides the share button when no handler is given', (t) async {
    await t.pumpWidget(_overlay());
    expect(find.text('SHARE SCORE'), findsNothing);
  });

  testWidgets('calls onShare when the share button is tapped', (t) async {
    var shared = 0;
    await t.pumpWidget(_overlay(onShare: () => shared++));
    await t.pumpAndSettle();
    await t.tap(find.text('SHARE SCORE'));
    expect(shared, 1);
  });
}
