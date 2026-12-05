import 'package:bloxie/core/constants/game_constants.dart';
import 'package:bloxie/game/logic/shapes_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShapesCatalog.all', () {
    test('shape ids are unique', () {
      final ids = ShapesCatalog.all.map((s) => s.id).toList();

      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every shape fits on the board and has a positive weight', () {
      for (final shape in ShapesCatalog.all) {
        expect(
          shape.rows,
          lessThanOrEqualTo(GameConstants.gridSize),
          reason: shape.id,
        );
        expect(
          shape.cols,
          lessThanOrEqualTo(GameConstants.gridSize),
          reason: shape.id,
        );
        expect(shape.cellCount, greaterThan(0), reason: shape.id);
        expect(shape.weight, greaterThan(0), reason: shape.id);
      }
    });

    test('every colour index is valid for a saved board', () {
      for (final shape in ShapesCatalog.all) {
        expect(shape.colorIndex, greaterThanOrEqualTo(0), reason: shape.id);
        expect(
          shape.colorIndex + 1,
          lessThanOrEqualTo(GameConstants.maxCellColorValue),
          reason: shape.id,
        );
      }
    });

    test('is unmodifiable', () {
      expect(
        () => ShapesCatalog.all.add(ShapesCatalog.all.first),
        throwsUnsupportedError,
      );
    });
  });

  group('lookup', () {
    test('byId returns the shape with that id', () {
      expect(ShapesCatalog.byId('sq2').id, 'sq2');
    });

    test('byId throws StateError for an unknown id', () {
      expect(() => ShapesCatalog.byId('nope'), throwsStateError);
    });

    test('find returns null for an unknown id instead of throwing', () {
      expect(ShapesCatalog.find('nope'), isNull);
      expect(ShapesCatalog.find('single')?.id, 'single');
    });
  });
}
