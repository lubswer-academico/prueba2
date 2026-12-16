import 'package:flutter/material.dart';

import '../../domain/entities/braking_event.dart';

class DangerousDrivingBanner extends StatelessWidget {
  final BrakingEvent alert;
  final VoidCallback onDismiss;

  const DangerousDrivingBanner({
    super.key,
    required this.alert,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localTime = alert.createdAt.toLocal();
    final timeStr =
        '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}:${localTime.second.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.error,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: colorScheme.onError,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡CONDUCCIÓN PELIGROSA DETECTADA!',
                  style: TextStyle(
                    color: colorScheme.onError,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '2 frenazos en menos de 1 minuto ($timeStr • ${alert.intensity.toStringAsFixed(1)} m/s²)',
                  style: TextStyle(
                    color: colorScheme.onError.withValues(alpha: 0.92),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: colorScheme.onError),
            tooltip: 'Descartar aviso',
          ),
        ],
      ),
    );
  }
}
