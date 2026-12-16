import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/services/gps_service.dart';

class SendCurrentPositionUseCase {
  final GpsService _gpsService;
  final LocationRepository _locationRepository;

  const SendCurrentPositionUseCase({
    required this._gpsService,
    required this._locationRepository,
  });

  Future<VehiclePosition> execute(String tripId) async {
    final point = await _gpsService.getCurrentPosition();
    final position = VehiclePosition(
      tripId: tripId,
      point: point,
      recordedAt: DateTime.now().toUtc(),
    );
    await _locationRepository.savePosition(position);
    return position;
  }
}
