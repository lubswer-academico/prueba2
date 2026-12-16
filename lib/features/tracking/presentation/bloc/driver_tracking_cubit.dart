import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../application/use_cases/request_location_permission_use_case.dart';
import '../../application/use_cases/send_current_position_use_case.dart';
import '../../domain/entities/vehicle_position.dart';

enum DriverLocationStatus {
  initializing,
  tracking,
  permissionDenied,
  error,
}

class DriverTrackingState extends Equatable {
  final DriverLocationStatus status;
  final VehiclePosition? lastSentPosition;
  final int sentCount;
  final String? message;

  const DriverTrackingState({
    this.status = DriverLocationStatus.initializing,
    this.lastSentPosition,
    this.sentCount = 0,
    this.message,
  });

  DriverTrackingState copyWith({
    DriverLocationStatus? status,
    VehiclePosition? lastSentPosition,
    int? sentCount,
    String? message,
    bool clearMessage = false,
  }) {
    return DriverTrackingState(
      status: status ?? this.status,
      lastSentPosition: lastSentPosition ?? this.lastSentPosition,
      sentCount: sentCount ?? this.sentCount,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, lastSentPosition, sentCount, message];
}

class DriverTrackingCubit extends Cubit<DriverTrackingState> {
  final String _tripId;
  final RequestLocationPermissionUseCase _requestPermissionUseCase;
  final SendCurrentPositionUseCase _sendCurrentPositionUseCase;

  Timer? _periodicTimer;
  bool _isSending = false;

  DriverTrackingCubit({
    required this._tripId,
    required this._requestPermissionUseCase,
    required this._sendCurrentPositionUseCase,
  }) : super(const DriverTrackingState());

  Future<void> startTracking() async {
    emit(state.copyWith(status: DriverLocationStatus.initializing));

    final granted = await _requestPermissionUseCase.execute();
    if (isClosed) return;

    if (!granted) {
      emit(
        state.copyWith(
          status: DriverLocationStatus.permissionDenied,
          message:
              'Necesitamos el permiso de ubicación para enviar la posición del vehículo cada 15 segundos al supervisor y calcular el tiempo estimado de llegada.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: DriverLocationStatus.tracking,
        clearMessage: true,
      ),
    );

    await _sendOnce();

    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(
      AppConstants.positionUpdateInterval,
      (_) => _sendOnce(),
    );
  }

  Future<void> _sendOnce() async {
    if (_isSending || isClosed) return;
    _isSending = true;

    try {
      final position = await _sendCurrentPositionUseCase.execute(_tripId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: DriverLocationStatus.tracking,
          lastSentPosition: position,
          sentCount: state.sentCount + 1,
          clearMessage: true,
        ),
      );
    } on LocationPermissionDeniedFailure catch (failure) {
      _periodicTimer?.cancel();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: DriverLocationStatus.permissionDenied,
            message: failure.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: DriverLocationStatus.error,
            message:
                'Error de conexión o de API. No se pudo enviar la ubicación.',
          ),
        );
      }
    } finally {
      _isSending = false;
    }
  }

  /// Stops periodic GPS sending immediately when exiting the role.
  void stopTracking() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  @override
  Future<void> close() {
    stopTracking();
    return super.close();
  }
}
