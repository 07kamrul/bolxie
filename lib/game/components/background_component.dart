import 'dart:math';
import 'dart:ui';

import 'package:bloxie/core/theme/game_skin.dart';
import 'package:flame/components.dart';

class _Drifter {
  _Drifter(this.x, this.y, this.size, this.speed, this.phase, this.color)
    : shape = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: size, height: size),
        Radius.circular(size * 0.22),
      );

  double x;
  double y;
  final double size;
  final double speed;
  final double phase;
  final Color color;

  /// Rounded square centred on the origin; built once, reused every frame.
  final RRect shape;
}

/// Skin gradient plus slow, faint blocks drifting upward. The drifters are
/// skipped entirely when [reduceMotion] is set.
class BackgroundComponent extends Component {
  BackgroundComponent(this.skin, {this.reduceMotion = false, int seed = 3})
    : _random = Random(seed),
      super(priority: 0);

  final GameSkin skin;
  final bool reduceMotion;
  final Random _random;
  final Paint _paint = Paint();
  final Paint _blockPaint = Paint();
  Rect _rect = Rect.zero;
  final List<_Drifter> _drifters = [];
  double _clock = 0;

  static const int _drifterCount = 12;
  static const double _drifterAlpha = 0.07;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _rect = Rect.fromLTWH(0, 0, size.x, size.y);
    _paint.shader = Gradient.linear(_rect.topCenter, _rect.bottomCenter, [
      skin.bgTop,
      skin.bgBottom,
    ]);
    _drifters
      ..clear()
      ..addAll(reduceMotion || size.x <= 0 ? const [] : _spawn(size));
  }

  List<_Drifter> _spawn(Vector2 size) {
    final base = min(size.x, size.y);
    return List.generate(_drifterCount, (_) {
      final s = base * (0.05 + _random.nextDouble() * 0.09);
      return _Drifter(
        _random.nextDouble() * size.x,
        _random.nextDouble() * size.y,
        s,
        base * (0.01 + _random.nextDouble() * 0.02),
        _random.nextDouble() * pi * 2,
        skin.palette[_random.nextInt(skin.palette.length)],
      );
    });
  }

  @override
  void update(double dt) {
    if (_drifters.isEmpty) return;
    _clock += dt;
    for (final d in _drifters) {
      d.y -= d.speed * dt;
      if (d.y < -d.size) {
        d.y = _rect.height + d.size;
        d.x = _random.nextDouble() * _rect.width;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(_rect, _paint);
    for (final d in _drifters) {
      _blockPaint.color = d.color.withValues(alpha: _drifterAlpha);
      canvas
        ..save()
        ..translate(d.x + sin(_clock * 0.6 + d.phase) * d.size * 0.4, d.y)
        ..rotate(sin(_clock * 0.3 + d.phase) * 0.4)
        ..drawRRect(d.shape, _blockPaint)
        ..restore();
    }
  }
}
