import 'package:equatable/equatable.dart';

import 'geo_point.dart';

class VehiclePosition extends Equatable {
  final String? id;
  final String tripId;
  final GeoPoint point;
  final DateTime recordedAt;

  const VehiclePosition({
    this.id,
    required this.tripId,
    required this.point,
    required this.recordedAt,
  });

  @override
  List<Object?> get props => [id, tripId, point, recordedAt];
}
