import '../../features/tracking/domain/entities/geo_point.dart';

/// Global domain and infrastructure configuration constants.
abstract final class AppConstants {
  /// Hardcoded trip identifier (no user authentication required).
  static const String defaultTripId = 'trip_demo_1';

  /// Fixed delivery point defined in Contexto.MD (-0.2105, -78.4910).
  static const GeoPoint deliveryPoint = GeoPoint(
    latitude: -0.2105,
    longitude: -78.4910,
  );

  /// Interval between automatic GPS position uploads by the driver.
  static const Duration positionUpdateInterval = Duration(seconds: 15);

  /// Time window to detect dangerous driving (2 hard brakes in < 60 s).
  static const Duration dangerousBrakingWindow = Duration(seconds: 60);

  /// Linear acceleration threshold (m/s^2) to classify a hard brake.
  static const double hardBrakingThreshold = 8.0;

  /// Short debounce to avoid counting a single brake spike twice.
  static const Duration hardBrakingCooldown = Duration(seconds: 2);

  /// Public OpenFreeMap vector style URL (no API key or quota limit).
  static const String openFreeMapStyleUrl =
      'https://tiles.openfreemap.org/styles/liberty';

  /// Public OSRM routing server base URL.
  static const String osrmBaseUrl = 'https://router.project-osrm.org';
}
