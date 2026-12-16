import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/routing_repository.dart';
import '../models/osrm_route_model.dart';

class OsrmRoutingRepository implements RoutingRepository {
  final http.Client _httpClient;
  final String _baseUrl;
  final Duration _timeout;

  const OsrmRoutingRepository({
    required this._httpClient,
    this._baseUrl = AppConstants.osrmBaseUrl,
    this._timeout = const Duration(seconds: 10),
  });

  @override
  Future<RouteEstimate> getRouteEstimate({
    required GeoPoint origin,
    required GeoPoint destination,
  }) async {
    // OSRM expects longitude,latitude order.
    final uri = Uri.parse(
      '$_baseUrl/route/v1/driving/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    try {
      final response = await _httpClient.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw const RouteCalculationFailure();
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['code'] != 'Ok') {
        throw const RouteCalculationFailure();
      }

      return OsrmRouteModel.fromOsrmJson(decoded).toEntity();
    } on RouteCalculationFailure {
      rethrow;
    } catch (_) {
      throw const RouteCalculationFailure();
    }
  }
}
