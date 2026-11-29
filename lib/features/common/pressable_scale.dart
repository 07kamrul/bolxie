import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shrinks [child] slightly while a pointer is down, without changing how the
/// wrapped button behaves. [onPressDown] fires once per press (tap sound).
class PressableScale extends StatefulWidget {
  const PressableScale({
    required this.child,
    super.key,
    this.onPressDown,
    this.pressedScale = 0.95,
  });

  final Widget child;
  final VoidCallback? onPressDown;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  void _setPressed({required bool value}) {
    if (_isPressed != value) setState(() => _isPressed = value);
  }

  void _onDown(PointerDownEvent _) {
    widget.onPressDown?.call();
    _setPressed(value: true);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    onPointerUp: (_) => _setPressed(value: false),
    onPointerCancel: (_) => _setPressed(value: false),
    child: AnimatedScale(
      scale: _isPressed ? widget.pressedScale : 1,
      duration: AppDurations.tap,
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}
