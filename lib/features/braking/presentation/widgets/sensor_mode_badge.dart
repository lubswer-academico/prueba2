import 'package:flutter/material.dart';

import '../../../session/domain/entities/sensor_mode.dart';

/// Always-visible badge showing whether sensor readings are Real or Simulated.
class SensorModeBadge extends StatelessWidget {
  final SensorMode mode;

  const SensorModeBadge({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final isSimulated = mode == SensorMode.simulated;
    final bgColor =
        isSimulated ? Colors.amber.shade100 : Colors.teal.shade100;
    final fgColor =
        isSimulated ? Colors.amber.shade900 : Colors.teal.shade900;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fgColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSimulated ? Icons.tune_rounded : Icons.sensors_rounded,
            size: 16,
            color: fgColor,
          ),
          const SizedBox(width: 6),
          Text(
            isSimulated ? 'Lectura: Simulada' : 'Lectura: Sensor Real',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
