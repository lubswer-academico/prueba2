import '../../domain/entities/geo_point.dart';
import '../../domain/entities/route_estimate.dart';

class OsrmRouteModel {
  final double distanceMeters;
  final double durationSeconds;
  final List<GeoPoint> routePoints;

  const OsrmRouteModel({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.routePoints,
  });

  factory OsrmRouteModel.fromOsrmJson(Map<String, dynamic> json) {
    final routes = json['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw const FormatException('OSRM response does not contain any route.');
    }

    final firstRoute = routes.first as Map<String, dynamic>;
    final distance = (firstRoute['distance'] as num).toDouble();
    final duration = (firstRoute['duration'] as num).toDouble();

    final points = <GeoPoint>[];
    final geometry = firstRoute['geometry'] as Map<String, dynamic>?;
    final coordinates = geometry?['coordinates'] as List<dynamic>?;

    if (coordinates != null) {
      for (final coord in coordinates) {
        if (coord is List && coord.length >= 2) {
          final lon = (coord[0] as num).toDouble();
          final lat = (coord[1] as num).toDouble();
          points.add(GeoPoint(latitude: lat, longitude: lon));
        }
      }
    }

    return OsrmRouteModel(
      distanceMeters: distance,
      durationSeconds: duration,
      routePoints: points,
    );
  }

  RouteEstimate toEntity() {
    return RouteEstimate(
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      routePoints: routePoints,
    );
  }
}
