import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../application/use_cases/get_route_estimate_use_case.dart';
import '../../application/use_cases/watch_vehicle_position_use_case.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/entities/vehicle_position.dart';

enum RouteEstimateStatus {
  idle,
  loading,
  loaded,
  error,
}

class SupervisorTrackingState extends Equatable {
  final VehiclePosition? vehiclePosition;
  final RouteEstimateStatus routeStatus;
  final RouteEstimate? routeEstimate;
  final String? routeErrorMessage;

  const SupervisorTrackingState({
    this.vehiclePosition,
    this.routeStatus = RouteEstimateStatus.idle,
    this.routeEstimate,
    this.routeErrorMessage,
  });

  SupervisorTrackingState copyWith({
    VehiclePosition? vehiclePosition,
    RouteEstimateStatus? routeStatus,
    RouteEstimate? routeEstimate,
    String? routeErrorMessage,
    bool clearRouteError = false,
  }) {
    return SupervisorTrackingState(
      vehiclePosition: vehiclePosition ?? this.vehiclePosition,
      routeStatus: routeStatus ?? this.routeStatus,
      routeEstimate: routeEstimate ?? this.routeEstimate,
      routeErrorMessage: clearRouteError
          ? null
          : (routeErrorMessage ?? this.routeErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
        vehiclePosition,
        routeStatus,
        routeEstimate,
        routeErrorMessage,
      ];
}

class SupervisorTrackingCubit extends Cubit<SupervisorTrackingState> {
  final String _tripId;
  final WatchVehiclePositionUseCase _watchVehiclePositionUseCase;
  final GetRouteEstimateUseCase _getRouteEstimateUseCase;

  StreamSubscription<VehiclePosition>? _positionSubscription;
  bool _hasRequestedInitialRoute = false;

  SupervisorTrackingCubit({
    required this._tripId,
    required this._watchVehiclePositionUseCase,
    required this._getRouteEstimateUseCase,
  }) : super(const SupervisorTrackingState());

  Future<void> initialize() async {
    try {
      final latest = await _watchVehiclePositionUseCase.getLatest(_tripId);
      if (!isClosed && latest != null) {
        emit(state.copyWith(vehiclePosition: latest));
        _hasRequestedInitialRoute = true;
        await refreshRouteEstimate();
      }
    } catch (_) {
      // Continue listening to realtime updates even if initial query fails.
    }

    _positionSubscription?.cancel();
    _positionSubscription = _watchVehiclePositionUseCase.watch(_tripId).listen(
      (position) {
        if (isClosed) return;
        emit(state.copyWith(vehiclePosition: position));

        if (!_hasRequestedInitialRoute) {
          _hasRequestedInitialRoute = true;
          refreshRouteEstimate();
        }
      },
      onError: (_) {
        // Keep supervisor screen responsive on transient stream errors.
      },
    );
  }

  Future<void> refreshRouteEstimate() async {
    final currentPos = state.vehiclePosition;
    if (currentPos == null) return;

    emit(
      state.copyWith(
        routeStatus: RouteEstimateStatus.loading,
        clearRouteError: true,
      ),
    );

    try {
      final estimate = await _getRouteEstimateUseCase.execute(
        origin: currentPos.point,
        destination: AppConstants.deliveryPoint,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          routeStatus: RouteEstimateStatus.loaded,
          routeEstimate: estimate,
          clearRouteError: true,
        ),
      );
    } on RouteCalculationFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            routeStatus: RouteEstimateStatus.error,
            routeErrorMessage: failure.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            routeStatus: RouteEstimateStatus.error,
            routeErrorMessage: 'No se pudo calcular el tiempo de llegada',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _positionSubscription?.cancel();
    return super.close();
  }
}
