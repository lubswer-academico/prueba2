import '../../domain/services/gps_service.dart';

class RequestLocationPermissionUseCase {
  final GpsService _gpsService;

  const RequestLocationPermissionUseCase(this._gpsService);

  Future<bool> execute() {
    return _gpsService.requestPermission();
  }
}
