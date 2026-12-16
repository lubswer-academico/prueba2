import '../entities/vehicle_position.dart';

/// Data boundary contract for storing and observing vehicle positions.
abstract class LocationRepository {
  Future<void> savePosition(VehiclePosition position);
  Future<VehiclePosition?> getLatestPosition(String tripId);
  Stream<VehiclePosition> watchLatestPosition(String tripId);
}
