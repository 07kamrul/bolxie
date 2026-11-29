import 'dart:math' as math;

import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One-shot confetti rain. Pure Flutter, deterministic from [seed].
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.seed = 7, this.pieceCount = 60});

  final int seed;
  final int pieceCount;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 2400);
  static const List<Color> _colors = [
    AppColors.pink,
    AppColors.orange,
    AppColors.blue,
    AppColors.gold,
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  )..forward();
  late final List<_Piece> _pieces = _buildPieces();

  List<_Piece> _buildPieces() {
    final random = math.Random(widget.seed);
    return List.generate(
      widget.pieceCount,
      (_) => _Piece(
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.35,
        speed: 0.7 + random.nextDouble() * 0.6,
        spin: random.nextDouble() * 6,
        size: 6 + random.nextDouble() * 8,
        color: _colors[random.nextInt(_colors.length)],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: _ConfettiPainter(_pieces, _controller),
        size: Size.infinite,
      ),
    ),
  );
}

class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.spin,
    required this.size,
    required this.color,
  });

  final double x;
  final double delay;
  final double speed;
  final double spin;
  final double size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.animation) : super(repaint: animation);

  final List<_Piece> pieces;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final t = ((animation.value - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      final y = -p.size + (size.height + p.size * 2) * t * p.speed;
      final sway = math.sin(t * 6 + p.spin) * 24;
      paint.color = p.color.withValues(alpha: 1 - t * t);
      canvas
        ..save()
        ..translate(p.x * size.width + sway, y)
        ..rotate(p.spin + t * 8)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
