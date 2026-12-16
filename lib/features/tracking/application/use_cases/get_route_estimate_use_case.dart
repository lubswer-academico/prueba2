import '../../domain/entities/geo_point.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/routing_repository.dart';

class GetRouteEstimateUseCase {
  final RoutingRepository _routingRepository;

  const GetRouteEstimateUseCase(this._routingRepository);

  Future<RouteEstimate> execute({
    required GeoPoint origin,
    required GeoPoint destination,
  }) {
    return _routingRepository.getRouteEstimate(
      origin: origin,
      destination: destination,
    );
  }
}
