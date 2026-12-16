import 'package:equatable/equatable.dart';

import 'geo_point.dart';

class RouteEstimate extends Equatable {
  final double distanceMeters;
  final double durationSeconds;
  final List<GeoPoint> routePoints;

  const RouteEstimate({
    required this.distanceMeters,
    required this.durationSeconds,
    this.routePoints = const [],
  });

  double get distanceKm => distanceMeters / 1000.0;
  int get durationMinutes => (durationSeconds / 60.0).ceil();

  @override
  List<Object?> get props => [distanceMeters, durationSeconds, routePoints];
}
