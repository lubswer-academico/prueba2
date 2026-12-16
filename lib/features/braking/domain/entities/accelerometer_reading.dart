import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../session/domain/entities/sensor_mode.dart';

/// Linear acceleration reading (without gravity, ~0 when stationary).
class AccelerometerReading extends Equatable {
  final double x;
  final double y;
  final double z;
  final double magnitude;
  final SensorMode mode;
  final DateTime timestamp;

  const AccelerometerReading({
    required this.x,
    required this.y,
    required this.z,
    required this.magnitude,
    required this.mode,
    required this.timestamp,
  });

  factory AccelerometerReading.fromAxes({
    required double x,
    required double y,
    required double z,
    required SensorMode mode,
    required DateTime timestamp,
  }) {
    final mag = math.sqrt((x * x) + (y * y) + (z * z));
    return AccelerometerReading(
      x: x,
      y: y,
      z: z,
      magnitude: mag,
      mode: mode,
      timestamp: timestamp,
    );
  }

  @override
  List<Object?> get props => [x, y, z, magnitude, mode, timestamp];
}
