import 'dart:async';

import '../../../session/domain/entities/sensor_mode.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/services/simulated_accelerometer_control.dart';

/// Simulated accelerometer for defense validation:
/// - Controlled manually via [setSimulatedValue] (slider).
/// - Supports [triggerSimulatedBrake] to produce a full braking spike event.
class SimulatedAccelerometerService implements SimulatedAccelerometerControl {
  final StreamController<AccelerometerReading> _controller =
      StreamController<AccelerometerReading>.broadcast();

  double _currentValue = 0.0;
  bool _isRunning = false;
  Timer? _spikeResetTimer;

  @override
  SensorMode get mode => SensorMode.simulated;

  @override
  Stream<AccelerometerReading> get readings => _controller.stream;

  @override
  double get currentValue => _currentValue;

  @override
  Future<void> start() async {
    _isRunning = true;
    _emit(_currentValue);
  }

  @override
  Future<void> stop() async {
    _isRunning = false;
    _spikeResetTimer?.cancel();
    _spikeResetTimer = null;
  }

  /// Updates the simulated linear acceleration from the UI slider.
  @override
  void setSimulatedValue(double value) {
    _currentValue = value;
    if (_isRunning) {
      _emit(value);
    }
  }

  /// Emits a brief strong deceleration spike (fraction of a second)
  /// so the exact same braking detection pipeline executes.
  @override
  void triggerSimulatedBrake({double intensity = 12.0}) {
    if (!_isRunning) return;

    _spikeResetTimer?.cancel();
    _emit(intensity);

    _spikeResetTimer = Timer(const Duration(milliseconds: 350), () {
      if (_isRunning) {
        _emit(_currentValue);
      }
    });
  }

  void _emit(double value) {
    if (_controller.isClosed) return;
    _controller.add(
      AccelerometerReading(
        x: value,
        y: 0.0,
        z: 0.0,
        magnitude: value.abs(),
        mode: SensorMode.simulated,
        timestamp: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
