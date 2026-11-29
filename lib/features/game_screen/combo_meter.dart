import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Flame chip that appears at combo 2 and grows and warms with the streak.
class ComboMeter extends StatelessWidget {
  const ComboMeter({required this.combo, super.key});

  final ValueListenable<int> combo;

  static const int minVisibleCombo = 2;
  static const int maxHeatCombo = 8;

  /// 0..1 heat used to scale the chip and shift its colour.
  @visibleForTesting
  static double heatFor(int combo) =>
      ((combo - minVisibleCombo) / (maxHeatCombo - minVisibleCombo)).clamp(
        0.0,
        1.0,
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: combo,
    builder: (_, value, __) {
      final visible = value >= minVisibleCombo;
      final heat = heatFor(value);
      final color = Color.lerp(AppColors.orange, AppColors.danger, heat)!;
      return Semantics(
        liveRegion: true,
        label: visible ? 'Combo $value' : null,
        excludeSemantics: true,
        child: AnimatedScale(
          scale: visible ? 1 + 0.25 * heat : 0.6,
          duration: AppDurations.fast,
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: AppDurations.fast,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, color: color),
                Text(
                  'x$value',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
