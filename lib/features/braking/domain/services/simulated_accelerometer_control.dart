import 'accelerometer_service.dart';

/// Pure domain contract for controllable simulated accelerometer input.
/// Keeps presentation completely decoupled from infrastructure.
abstract class SimulatedAccelerometerControl implements AccelerometerService {
  double get currentValue;
  void setSimulatedValue(double value);
  void triggerSimulatedBrake({double intensity = 12.0});
}
