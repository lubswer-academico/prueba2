import '../entities/geo_point.dart';
import '../entities/route_estimate.dart';

/// Data boundary contract for road routing (OSRM).
abstract class RoutingRepository {
  Future<RouteEstimate> getRouteEstimate({
    required GeoPoint origin,
    required GeoPoint destination,
  });
}
