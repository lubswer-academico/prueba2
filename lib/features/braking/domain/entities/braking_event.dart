import 'package:equatable/equatable.dart';

import '../../../session/domain/entities/sensor_mode.dart';

class BrakingEvent extends Equatable {
  final String? id;
  final String tripId;
  final double intensity;
  final double? latitude;
  final double? longitude;
  final SensorMode sensorMode;
  final bool isDangerousAlert;
  final DateTime createdAt;

  const BrakingEvent({
    this.id,
    required this.tripId,
    required this.intensity,
    this.latitude,
    this.longitude,
    required this.sensorMode,
    required this.isDangerousAlert,
    required this.createdAt,
  });

  BrakingEvent copyWith({
    String? id,
    String? tripId,
    double? intensity,
    double? latitude,
    double? longitude,
    SensorMode? sensorMode,
    bool? isDangerousAlert,
    DateTime? createdAt,
  }) {
    return BrakingEvent(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      intensity: intensity ?? this.intensity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      sensorMode: sensorMode ?? this.sensorMode,
      isDangerousAlert: isDangerousAlert ?? this.isDangerousAlert,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        tripId,
        intensity,
        latitude,
        longitude,
        sensorMode,
        isDangerousAlert,
        createdAt,
      ];
}
