import 'package:flutter/material.dart';

import '../../../../core/config/app_theme.dart';
import '../../../session/domain/entities/sensor_mode.dart';

/// Always-visible badge showing whether sensor readings are Real or Simulated.
class SensorModeBadge extends StatelessWidget {
  final SensorMode mode;

  const SensorModeBadge({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final isSimulated = mode == SensorMode.simulated;
    final bgColor = isSimulated ? AppColors.amberSoft : AppColors.tealSoft;
    final fgColor = isSimulated ? AppColors.amber : AppColors.teal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fgColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSimulated ? Icons.tune_rounded : Icons.sensors_rounded,
            size: 15,
            color: fgColor,
          ),
          const SizedBox(width: 5),
          Text(
            isSimulated ? 'Simulado' : 'Sensor Real',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
