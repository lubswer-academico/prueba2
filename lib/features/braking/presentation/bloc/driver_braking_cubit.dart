import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../session/domain/entities/sensor_mode.dart';
import '../../../tracking/domain/entities/geo_point.dart';
import '../../application/use_cases/register_braking_use_case.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/rules/hard_braking_rule.dart';
import '../../domain/services/accelerometer_service.dart';
import '../../domain/services/simulated_accelerometer_control.dart';

class DriverBrakingState extends Equatable {
  final SensorMode sensorMode;
  final AccelerometerReading? latestReading;
  final double sliderValue;
  final int recordedBrakesCount;
  final BrakingEvent? lastBrakingEvent;
  final String? statusMessage;
  final String? errorMessage;

  const DriverBrakingState({
    required this.sensorMode,
    this.latestReading,
    this.sliderValue = 0.0,
    this.recordedBrakesCount = 0,
    this.lastBrakingEvent,
    this.statusMessage,
    this.errorMessage,
  });

  bool get isSimulated => sensorMode == SensorMode.simulated;

  DriverBrakingState copyWith({
    AccelerometerReading? latestReading,
    double? sliderValue,
    int? recordedBrakesCount,
    BrakingEvent? lastBrakingEvent,
    String? statusMessage,
    bool clearStatusMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return DriverBrakingState(
      sensorMode: sensorMode,
      latestReading: latestReading ?? this.latestReading,
      sliderValue: sliderValue ?? this.sliderValue,
      recordedBrakesCount: recordedBrakesCount ?? this.recordedBrakesCount,
      lastBrakingEvent: lastBrakingEvent ?? this.lastBrakingEvent,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        sensorMode,
        latestReading,
        sliderValue,
        recordedBrakesCount,
        lastBrakingEvent,
        statusMessage,
        errorMessage,
      ];
}

class DriverBrakingCubit extends Cubit<DriverBrakingState> {
  final String _tripId;
  final AccelerometerService _accelerometerService;
  final RegisterBrakingUseCase _registerBrakingUseCase;
  final HardBrakingRule _hardBrakingRule;
  final GeoPoint? Function() _currentPositionProvider;

  StreamSubscription<AccelerometerReading>? _readingSubscription;
  DateTime? _lastDetectedAt;
  Future<void> _saveQueue = Future<void>.value();

  DriverBrakingCubit({
    required this._tripId,
    required AccelerometerService accelerometerService,
    required this._registerBrakingUseCase,
    required this._currentPositionProvider,
    this._hardBrakingRule = const HardBrakingRule(),
  })  : _accelerometerService = accelerometerService,
        super(DriverBrakingState(sensorMode: accelerometerService.mode));

  Future<void> startMonitoring() async {
    _readingSubscription?.cancel();
    _readingSubscription = _accelerometerService.readings.listen(
      _onReading,
      onError: (Object error) {
        if (!isClosed) {
          emit(state.copyWith(errorMessage: 'Error en sensor: $error'));
        }
      },
    );
    await _accelerometerService.start();
  }

  void updateSimulatedSlider(double value) {
    final service = _accelerometerService;
    if (service is SimulatedAccelerometerControl) {
      emit(state.copyWith(sliderValue: value, clearErrorMessage: true));
      service.setSimulatedValue(value);
    }
  }

  void simulateHardBrake() {
    final service = _accelerometerService;
    if (service is SimulatedAccelerometerControl) {
      // Each explicit button press is an intentional distinct brake event,
      // so it must not be swallowed by the hardware anti-bounce cooldown.
      _lastDetectedAt = null;
      service.triggerSimulatedBrake();
    }
  }

  void _onReading(AccelerometerReading reading) {
    if (isClosed) return;
    emit(state.copyWith(latestReading: reading, clearErrorMessage: true));

    final detected = _hardBrakingRule.isHardBrake(
      reading: reading,
      lastDetectedAt: _lastDetectedAt,
    );

    if (!detected) return;

    _lastDetectedAt = reading.timestamp;
    _saveQueue = _saveQueue.then((_) => _processBrakeEvent(reading));
  }

  Future<void> _processBrakeEvent(AccelerometerReading reading) async {
    if (isClosed) return;
    try {
      final saved = await _registerBrakingUseCase.execute(
        tripId: _tripId,
        intensity: reading.magnitude,
        sensorMode: reading.mode,
        currentPosition: _currentPositionProvider(),
        occurredAt: reading.timestamp,
      );

      if (isClosed) return;
      final msg = saved.isDangerousAlert
          ? '¡Alerta enviada! 2 frenazos en menos de 1 minuto.'
          : 'Frenazo aislado registrado (sin aviso al supervisor).';

      emit(
        state.copyWith(
          recordedBrakesCount: state.recordedBrakesCount + 1,
          lastBrakingEvent: saved,
          statusMessage: msg,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage:
                'Error de conexión o de API. No se pudo registrar el frenazo.',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _readingSubscription?.cancel();
    await _accelerometerService.stop();
    _registerBrakingUseCase.reset();
    return super.close();
  }
}
