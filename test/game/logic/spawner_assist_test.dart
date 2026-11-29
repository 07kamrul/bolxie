import 'dart:math';

import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/placement.dart';
import 'package:bloxie/game/logic/shape.dart';
import 'package:bloxie/game/logic/spawner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  group('Spawner.hasPlayableOrder', () {
    test('is true when every piece fits one after another', () {
      expect(
        Spawner.hasPlayableOrder(BoardState.empty(), [sq3, sq3, sq3]),
        isTrue,
      );
    });

    test('is false when pieces cannot all be placed in any order', () {
      // Checkerboard with exactly one horizontal pair free: no line can
      // clear, so a second h2 never finds room.
      final board = BoardState.fromRows([
        '..X.X.X.',
        'X.X.X.X.',
        '.X.X.X.X',
        'X.X.X.X.',
        '.X.X.X.X',
        'X.X.X.X.',
        '.X.X.X.X',
        'X.X.X.X.',
      ]);
      expect(Spawner.hasPlayableOrder(board, [h2, h2, null]), isFalse);
    });

    test('counts lines cleared by an earlier piece as freed space', () {
      final board = BoardState.fromRows([
        'XXXXXXX.',
        ...List.filled(7, 'XXXXXXXX'),
      ]);
      // single clears row 0 (and col 7 neighbours), freeing room for h3.
      expect(Spawner.hasPlayableOrder(board, [single, h3, null]), isTrue);
    });

    test('ignores empty slots', () {
      expect(
        Spawner.hasPlayableOrder(BoardState.empty(), [null, null, null]),
        isTrue,
      );
    });
  });

  group('Spawner variety and assistance', () {
    test('never deals three identical shapes', () {
      for (var seed = 0; seed < 150; seed++) {
        final tray = Spawner(random: Random(seed)).nextTray(BoardState.empty());
        final ids = tray.map((s) => s!.id).toSet();
        expect(ids.length, greaterThan(1), reason: 'seed $seed');
      }
    });

    test('keeps a playable order on a crowded board', () {
      final board = BoardState.fromRows([
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXX.....',
        'XXX.....',
      ]);
      for (var seed = 0; seed < 60; seed++) {
        final tray = Spawner(random: Random(seed)).nextTray(board);
        expect(
          tray.any((s) => s != null && Placement.anyFit(board, s)),
          isTrue,
          reason: 'seed $seed',
        );
      }
    });

    test('offers a line-completing shape on a crowded board', () {
      final board = BoardState.fromRows([
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'XXXXXXX.',
        'X.......',
        'X.......',
      ]);
      var helpful = 0;
      const runs = 100;
      for (var seed = 0; seed < runs; seed++) {
        final tray = Spawner(random: Random(seed)).nextTray(board);
        final hasClear = tray.any(
          (s) => s != null && _canClear(board, s),
        );
        if (hasClear) helpful++;
      }
      expect(helpful, greaterThanOrEqualTo(95));
    });
  });
}

bool _canClear(BoardState board, ShapeDef shape) {
  for (var r = 0; r < 8; r++) {
    for (var c = 0; c < 8; c++) {
      if (!Placement.linesCompletedBy(board, shape, r, c).isEmpty) {
        return true;
      }
    }
  }
  return false;
}
