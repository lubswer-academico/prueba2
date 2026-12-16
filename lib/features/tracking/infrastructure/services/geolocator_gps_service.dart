import 'package:geolocator/geolocator.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/services/gps_service.dart';

class GeolocatorGpsService implements GpsService {
  @override
  Future<bool> requestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Future<GeoPoint> getCurrentPosition() async {
    final granted = await requestPermission();
    if (!granted) {
      throw const LocationPermissionDeniedFailure();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    return GeoPoint(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
