import '../../../session/domain/entities/sensor_mode.dart';
import '../entities/accelerometer_reading.dart';

/// Hardware abstraction for linear acceleration readings.
/// Implemented by both RealAccelerometerService and SimulatedAccelerometerService.
abstract class AccelerometerService {
  SensorMode get mode;
  Stream<AccelerometerReading> get readings;

  Future<void> start();
  Future<void> stop();
}
