import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_constants.dart';
import '../../domain/entities/app_role.dart';
import '../../domain/entities/sensor_mode.dart';
import '../../domain/entities/session_config.dart';

class SessionState extends Equatable {
  final SensorMode selectedSensorMode;
  final SessionConfig? activeSession;

  const SessionState({
    this.selectedSensorMode = SensorMode.real,
    this.activeSession,
  });

  SessionState copyWith({
    SensorMode? selectedSensorMode,
    SessionConfig? activeSession,
    bool clearActiveSession = false,
  }) {
    return SessionState(
      selectedSensorMode: selectedSensorMode ?? this.selectedSensorMode,
      activeSession:
          clearActiveSession ? null : (activeSession ?? this.activeSession),
    );
  }

  @override
  List<Object?> get props => [selectedSensorMode, activeSession];
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit() : super(const SessionState());

  void toggleSensorMode(SensorMode mode) {
    emit(state.copyWith(selectedSensorMode: mode));
  }

  SessionConfig enterRole(AppRole role) {
    final config = SessionConfig(
      role: role,
      sensorMode: state.selectedSensorMode,
      tripId: AppConstants.defaultTripId,
    );
    emit(state.copyWith(activeSession: config));
    return config;
  }

  void exitRole() {
    emit(state.copyWith(clearActiveSession: true));
  }
}
