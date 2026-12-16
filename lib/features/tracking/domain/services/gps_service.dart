import '../entities/geo_point.dart';

/// Hardware abstraction for GPS permissions and coordinates.
abstract class GpsService {
  /// Requests location permission. Returns `true` if granted, `false` if denied.
  Future<bool> requestPermission();

  /// Reads the current GPS coordinate.
  Future<GeoPoint> getCurrentPosition();
}
