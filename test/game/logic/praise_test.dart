import 'package:bloxie/game/logic/praise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Praise.forClear', () {
    test('has no praise for a single line with no combo', () {
      expect(Praise.forClear(lines: 1, combo: 1), isNull);
    });

    test('scales with lines cleared at once', () {
      expect(Praise.forClear(lines: 2, combo: 1)?.text, 'GREAT!');
      expect(Praise.forClear(lines: 3, combo: 1)?.text, 'AMAZING!');
      expect(Praise.forClear(lines: 4, combo: 1)?.text, 'UNBELIEVABLE!');
    });

    test('rewards long combos even for single lines', () {
      expect(Praise.forClear(lines: 1, combo: 3)?.text, 'GOOD!');
      expect(Praise.forClear(lines: 1, combo: 6)?.text, 'AMAZING!');
    });

    test('uses the higher of line tier and combo tier', () {
      expect(Praise.forClear(lines: 2, combo: 8)?.text, 'UNBELIEVABLE!');
    });

    test('tiers grow monotonically', () {
      final tiers = [
        for (var l = 2; l <= 5; l++) Praise.forClear(lines: l, combo: 1)!.tier,
      ];
      expect(tiers, orderedEquals([...tiers]..sort()));
    });
  });
}
