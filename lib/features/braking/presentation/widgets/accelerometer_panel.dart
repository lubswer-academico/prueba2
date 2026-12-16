import 'package:flutter/material.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/config/app_theme.dart';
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
    final reading = state.latestReading;
    final magnitude = reading?.magnitude ?? 0.0;
    final progress =
        (magnitude / (AppConstants.hardBrakingThreshold * 1.5)).clamp(0.0, 1.0);
    final isOverThreshold = magnitude >= AppConstants.hardBrakingThreshold;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.speed_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Acelerómetro',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SensorModeBadge(mode: state.sensorMode),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isOverThreshold ? AppColors.dangerSoft : AppColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isOverThreshold
                      ? AppColors.danger.withValues(alpha: 0.4)
                      : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        magnitude.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: isOverThreshold
                              ? AppColors.danger
                              : AppColors.navy,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'm/s²',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Umbral: ${AppConstants.hardBrakingThreshold.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      color:
                          isOverThreshold ? AppColors.danger : AppColors.primary,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _AxisChip(label: 'X', value: reading?.x ?? 0.0),
                      const SizedBox(width: 8),
                      _AxisChip(label: 'Y', value: reading?.y ?? 0.0),
                      const SizedBox(width: 8),
                      _AxisChip(label: 'Z', value: reading?.z ?? 0.0),
                    ],
                  ),
                ],
              ),
            ),
            if (state.isSimulated) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.science_rounded,
                          size: 18,
                          color: AppColors.amber,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Controles de simulación',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Text(
                          '0',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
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
                        const Text(
                          '15',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: onSimulateBrake,
                        icon: const Icon(Icons.car_crash_rounded),
                        label: const Text('Simular frenazo'),
                      ),
                    ),
                  ],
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
                      ? AppColors.dangerSoft
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      (state.lastBrakingEvent?.isDangerousAlert ?? false)
                          ? Icons.warning_amber_rounded
                          : Icons.info_outline_rounded,
                      size: 20,
                      color: (state.lastBrakingEvent?.isDangerousAlert ?? false)
                          ? AppColors.danger
                          : AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.statusMessage!,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: (state.lastBrakingEvent?.isDangerousAlert ??
                                  false)
                              ? AppColors.danger
                              : AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                state.errorMessage!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Frenazos registrados en esta sesión: ${state.recordedBrakesCount}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AxisChip extends StatelessWidget {
  final String label;
  final double value;

  const _AxisChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          '$label: ${value.toStringAsFixed(2)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
