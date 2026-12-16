import '../../../session/domain/entities/sensor_mode.dart';
import '../../domain/entities/braking_event.dart';

class BrakingEventModel {
  final String? id;
  final String tripId;
  final double intensity;
  final double? latitude;
  final double? longitude;
  final String sensorMode;
  final bool isDangerousAlert;
  final DateTime createdAt;

  const BrakingEventModel({
    this.id,
    required this.tripId,
    required this.intensity,
    this.latitude,
    this.longitude,
    required this.sensorMode,
    required this.isDangerousAlert,
    required this.createdAt,
  });

  factory BrakingEventModel.fromJson(Map<String, dynamic> json) {
    return BrakingEventModel(
      id: json['id'] as String?,
      tripId: json['trip_id'] as String,
      intensity: (json['intensity'] as num).toDouble(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      sensorMode: json['sensor_mode'] as String,
      isDangerousAlert: json['is_dangerous_alert'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    );
  }

  factory BrakingEventModel.fromEntity(BrakingEvent entity) {
    return BrakingEventModel(
      id: entity.id,
      tripId: entity.tripId,
      intensity: entity.intensity,
      latitude: entity.latitude,
      longitude: entity.longitude,
      sensorMode:
          entity.sensorMode == SensorMode.simulated ? 'simulated' : 'real',
      isDangerousAlert: entity.isDangerousAlert,
      createdAt: entity.createdAt.toUtc(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'trip_id': tripId,
      'intensity': intensity,
      'latitude': latitude,
      'longitude': longitude,
      'sensor_mode': sensorMode,
      'is_dangerous_alert': isDangerousAlert,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  BrakingEvent toEntity() {
    return BrakingEvent(
      id: id,
      tripId: tripId,
      intensity: intensity,
      latitude: latitude,
      longitude: longitude,
      sensorMode:
          sensorMode == 'simulated' ? SensorMode.simulated : SensorMode.real,
      isDangerousAlert: isDangerousAlert,
      createdAt: createdAt,
    );
  }
}
