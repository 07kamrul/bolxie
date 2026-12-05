import 'package:bloxie/game/logic/shape.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShapeDef.fromPattern', () {
    test('records an offset for every X cell, row by row', () {
      final shape = ShapeDef.fromPattern('l', [
        'X.',
        'X.',
        'XX',
      ], colorIndex: 0);

      expect(shape.rowOffsets, [0, 1, 2, 2]);
      expect(shape.colOffsets, [0, 0, 0, 1]);
      expect(shape.cellCount, 4);
    });

    test('bounding box uses the pattern height and widest row', () {
      final shape = ShapeDef.fromPattern('t', ['XXX', '.X'], colorIndex: 0);

      expect(shape.rows, 2);
      expect(shape.cols, 3);
    });

    test('keeps id, colour and weight, with a default weight of 10', () {
      final weighted = ShapeDef.fromPattern(
        'sq2',
        ['XX', 'XX'],
        colorIndex: 5,
        weight: 12,
      );
      final defaulted = ShapeDef.fromPattern('single', ['X'], colorIndex: 1);

      expect(weighted.id, 'sq2');
      expect(weighted.colorIndex, 5);
      expect(weighted.weight, 12);
      expect(defaulted.weight, 10);
    });

    test('offsets are unmodifiable', () {
      final shape = ShapeDef.fromPattern('h2', ['XX'], colorIndex: 0);

      expect(() => shape.rowOffsets.add(0), throwsUnsupportedError);
      expect(() => shape.colOffsets.add(0), throwsUnsupportedError);
    });

    test('asserts on a pattern with no cells', () {
      expect(
        () => ShapeDef.fromPattern('blank', ['..'], colorIndex: 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
