import '../../domain/entities/geo_point.dart';
import '../../domain/entities/vehicle_position.dart';

class VehiclePositionModel {
  final String? id;
  final String tripId;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  const VehiclePositionModel({
    this.id,
    required this.tripId,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
  });

  factory VehiclePositionModel.fromJson(Map<String, dynamic> json) {
    return VehiclePositionModel(
      id: json['id'] as String?,
      tripId: json['trip_id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String).toUtc(),
    );
  }

  factory VehiclePositionModel.fromEntity(VehiclePosition entity) {
    return VehiclePositionModel(
      id: entity.id,
      tripId: entity.tripId,
      latitude: entity.point.latitude,
      longitude: entity.point.longitude,
      recordedAt: entity.recordedAt.toUtc(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'trip_id': tripId,
      'latitude': latitude,
      'longitude': longitude,
      'recorded_at': recordedAt.toUtc().toIso8601String(),
    };
  }

  VehiclePosition toEntity() {
    return VehiclePosition(
      id: id,
      tripId: tripId,
      point: GeoPoint(latitude: latitude, longitude: longitude),
      recordedAt: recordedAt,
    );
  }
}
