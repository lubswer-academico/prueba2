import 'package:flutter/material.dart';

import '../../../../core/config/app_constants.dart';
import '../bloc/driver_braking_cubit.dart';
import 'sensor_mode_badge.dart';

class AccelerometerPanel extends StatelessWidget {
  final DriverBrakingState state;
  final ValueChanged<double> onSliderChanged;
  final VoidCallback onSimulateBrake;

  const AccelerometerPanel({
    super.key,
    required this.state,
    required this.onSliderChanged,
    required this.onSimulateBrake,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = state.latestReading;
    final magnitude = reading?.magnitude ?? 0.0;
    final progress =
        (magnitude / (AppConstants.hardBrakingThreshold * 1.5)).clamp(0.0, 1.0);
    final isOverThreshold = magnitude >= AppConstants.hardBrakingThreshold;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Acelerómetro',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SensorModeBadge(mode: state.sensorMode),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  magnitude.toStringAsFixed(2),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isOverThreshold
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'm/s²',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: isOverThreshold
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'X: ${(reading?.x ?? 0.0).toStringAsFixed(2)}  •  '
              'Y: ${(reading?.y ?? 0.0).toStringAsFixed(2)}  •  '
              'Z: ${(reading?.z ?? 0.0).toStringAsFixed(2)}  '
              '(Umbral frenazo: ${AppConstants.hardBrakingThreshold.toStringAsFixed(1)} m/s²)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (state.isSimulated) ...[
              const Divider(height: 28),
              Text(
                'Controles de simulación',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text('0'),
                  Expanded(
                    child: Slider(
                      value: state.sliderValue,
                      min: 0.0,
                      max: 15.0,
                      divisions: 30,
                      label: '${state.sliderValue.toStringAsFixed(1)} m/s²',
                      onChanged: onSliderChanged,
                    ),
                  ),
                  const Text('15'),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onSimulateBrake,
                  icon: const Icon(Icons.car_crash_rounded),
                  label: const Text(
                    'Simular frenazo',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            if (state.statusMessage != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (state.lastBrakingEvent?.isDangerousAlert ?? false)
                      ? theme.colorScheme.errorContainer
                      : theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  state.statusMessage!,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: (state.lastBrakingEvent?.isDangerousAlert ?? false)
                        ? theme.colorScheme.onErrorContainer
                        : theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                state.errorMessage!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Frenazos registrados en esta sesión: ${state.recordedBrakesCount}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
