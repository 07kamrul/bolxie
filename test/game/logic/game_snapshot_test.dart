import 'dart:convert';

import 'package:bloxie/game/logic/board_state.dart';
import 'package:bloxie/game/logic/game_session.dart';
import 'package:bloxie/game/logic/game_snapshot.dart';
import 'package:bloxie/game/logic/placement.dart';
import 'package:bloxie/game/logic/shapes_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

GameState _state() {
  final board = Placement.place(
    BoardState.empty(),
    ShapesCatalog.byId('h3'),
    2,
    1,
    4,
  );
  return GameState(
    board: board,
    tray: [ShapesCatalog.byId('sq2'), null, ShapesCatalog.byId('v3')],
    score: 321,
    combo: 2,
    linesCleared: 5,
    moves: 9,
    isGameOver: false,
    reviveUsed: true,
  );
}

void main() {
  group('GameSnapshot', () {
    test('round-trips a state through JSON', () {
      final encoded = GameSnapshot.encode(_state());
      final restored = GameSnapshot.decode(encoded)!;
      expect(restored.board, _state().board);
      expect(restored.tray.map((s) => s?.id), ['sq2', null, 'v3']);
      expect(restored.score, 321);
      expect(restored.combo, 2);
      expect(restored.linesCleared, 5);
      expect(restored.moves, 9);
      expect(restored.reviveUsed, isTrue);
      expect(restored.isGameOver, isFalse);
    });

    test('returns null for garbage input', () {
      expect(GameSnapshot.decode('not json'), isNull);
      expect(GameSnapshot.decode('[]'), isNull);
      expect(GameSnapshot.decode(''), isNull);
    });

    test('returns null for an unknown version', () {
      final map = jsonDecode(GameSnapshot.encode(_state())) as Map;
      map['v'] = 999;
      expect(GameSnapshot.decode(jsonEncode(map)), isNull);
    });

    test('returns null for an unknown shape id', () {
      final map = jsonDecode(GameSnapshot.encode(_state())) as Map;
      map['tray'] = ['nope', null, null];
      expect(GameSnapshot.decode(jsonEncode(map)), isNull);
    });

    test('returns null when the board has the wrong size', () {
      final map = jsonDecode(GameSnapshot.encode(_state())) as Map;
      map['board'] = [1, 2, 3];
      expect(GameSnapshot.decode(jsonEncode(map)), isNull);
    });

    test('returns null for out-of-range cell values', () {
      final map = jsonDecode(GameSnapshot.encode(_state())) as Map;
      map['board'] = List<int>.filled(64, -5);
      expect(GameSnapshot.decode(jsonEncode(map)), isNull);
    });

    test('refuses to save a finished game', () {
      final over = _state().copyWith(isGameOver: true);
      expect(GameSnapshot.shouldSave(over), isFalse);
      expect(GameSnapshot.shouldSave(_state()), isTrue);
      expect(
        GameSnapshot.shouldSave(_state().copyWith(moves: 0)),
        isFalse,
        reason: 'nothing worth continuing before the first move',
      );
    });
  });
}
