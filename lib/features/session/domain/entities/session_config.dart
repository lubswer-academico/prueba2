import 'package:equatable/equatable.dart';

import 'app_role.dart';
import 'sensor_mode.dart';

/// Immutable configuration established on the role selection screen.
/// Once inside a role screen, [sensorMode] cannot be changed until exiting.
class SessionConfig extends Equatable {
  final AppRole role;
  final SensorMode sensorMode;
  final String tripId;

  const SessionConfig({
    required this.role,
    required this.sensorMode,
    required this.tripId,
  });

  @override
  List<Object?> get props => [role, sensorMode, tripId];
}
