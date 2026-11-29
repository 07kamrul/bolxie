import 'dart:ui';

import 'package:bloxie/core/theme/skins.dart';
import 'package:bloxie/game/components/block_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final hasPatterns in [false, true]) {
    test('draws every palette colour (patterns: $hasPatterns)', () {
      final skin = Skins.byId(Skins.defaultId);
      final painter = BlockPainter(
        cell: 40,
        skin: skin,
        hasPatterns: hasPatterns,
      );
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      for (var i = 0; i < skin.palette.length + 3; i++) {
        painter.drawBlock(canvas, 0, 0, i);
      }
      painter.drawCell(canvas, 0, 0, BlockPainter.stoneIndex);
      expect(recorder.endRecording, returnsNormally);
    });
  }
}
