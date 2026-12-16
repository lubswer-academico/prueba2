import '../entities/accelerometer_reading.dart';

/// Evaluates whether an [AccelerometerReading] constitutes a hard brake,
/// applying a short cooldown so a single deceleration spike is not counted twice.
class HardBrakingRule {
  final double threshold;
  final Duration cooldown;

  const HardBrakingRule({
    this.threshold = 8.0,
    this.cooldown = const Duration(seconds: 2),
  });

  bool isHardBrake({
    required AccelerometerReading reading,
    DateTime? lastDetectedAt,
  }) {
    if (reading.magnitude < threshold) {
      return false;
    }
    if (lastDetectedAt != null &&
        reading.timestamp.difference(lastDetectedAt) < cooldown) {
      return false;
    }
    return true;
  }
}
