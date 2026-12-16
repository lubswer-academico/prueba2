import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/location_repository.dart';

class WatchVehiclePositionUseCase {
  final LocationRepository _locationRepository;

  const WatchVehiclePositionUseCase(this._locationRepository);

  Future<VehiclePosition?> getLatest(String tripId) {
    return _locationRepository.getLatestPosition(tripId);
  }

  Stream<VehiclePosition> watch(String tripId) {
    return _locationRepository.watchLatestPosition(tripId);
  }
}
