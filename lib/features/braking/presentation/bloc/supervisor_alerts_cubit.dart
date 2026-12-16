import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/use_cases/watch_dangerous_alerts_use_case.dart';
import '../../domain/entities/braking_event.dart';

class SupervisorAlertsState extends Equatable {
  final BrakingEvent? activeAlert;
  final int totalAlertsReceived;

  const SupervisorAlertsState({
    this.activeAlert,
    this.totalAlertsReceived = 0,
  });

  SupervisorAlertsState copyWith({
    BrakingEvent? activeAlert,
    bool clearActiveAlert = false,
    int? totalAlertsReceived,
  }) {
    return SupervisorAlertsState(
      activeAlert: clearActiveAlert ? null : (activeAlert ?? this.activeAlert),
      totalAlertsReceived: totalAlertsReceived ?? this.totalAlertsReceived,
    );
  }

  @override
  List<Object?> get props => [activeAlert, totalAlertsReceived];
}

class SupervisorAlertsCubit extends Cubit<SupervisorAlertsState> {
  final WatchDangerousAlertsUseCase _watchDangerousAlertsUseCase;
  StreamSubscription<BrakingEvent>? _subscription;

  SupervisorAlertsCubit({
    required this._watchDangerousAlertsUseCase,
  }) : super(const SupervisorAlertsState());

  void startWatching(String tripId) {
    _subscription?.cancel();
    _subscription = _watchDangerousAlertsUseCase.execute(tripId).listen(
      (alert) {
        if (!isClosed) {
          emit(
            state.copyWith(
              activeAlert: alert,
              totalAlertsReceived: state.totalAlertsReceived + 1,
            ),
          );
        }
      },
      onError: (_) {
        // Keep supervisor UI alive on transient realtime errors.
      },
    );
  }

  void dismissAlert() {
    emit(state.copyWith(clearActiveAlert: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
