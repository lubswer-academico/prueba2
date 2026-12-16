import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import '../../../session/domain/entities/sensor_mode.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/services/accelerometer_service.dart';

/// Reads linear acceleration (gravity removed) from the device hardware.
/// Applies a tiny noise deadzone so micro-vibrations (~0.01-0.05 m/s^2) on a
/// stationary table read cleanly as 0.00 m/s^2 without affecting motion detection.
class RealAccelerometerService implements AccelerometerService {
  static const double _noiseDeadzone = 0.08;

  final StreamController<AccelerometerReading> _controller =
      StreamController<AccelerometerReading>.broadcast();

  StreamSubscription<UserAccelerometerEvent>? _subscription;

  @override
  SensorMode get mode => SensorMode.real;

  @override
  Stream<AccelerometerReading> get readings => _controller.stream;

  @override
  Future<void> start() async {
    if (_subscription != null) return;

    _subscription = userAccelerometerEventStream().listen(
      (event) {
        if (_controller.isClosed) return;
        final now = DateTime.now().toUtc();
        final raw = AccelerometerReading.fromAxes(
          x: event.x,
          y: event.y,
          z: event.z,
          mode: SensorMode.real,
          timestamp: now,
        );

        final reading = raw.magnitude < _noiseDeadzone
            ? AccelerometerReading(
                x: 0.0,
                y: 0.0,
                z: 0.0,
                magnitude: 0.0,
                mode: SensorMode.real,
                timestamp: now,
              )
            : raw;

        _controller.add(reading);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!_controller.isClosed) {
          _controller.addError(error, stackTrace);
        }
      },
    );
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
