import 'package:equatable/equatable.dart';

/// Base class for typed domain/application failures.
abstract class AppFailure extends Equatable implements Exception {
  final String message;

  const AppFailure(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

class LocationPermissionDeniedFailure extends AppFailure {
  const LocationPermissionDeniedFailure([
    super.message =
        'Se requiere permiso de ubicación para compartir la posición del vehículo con el supervisor.',
  ]);
}

class RouteCalculationFailure extends AppFailure {
  const RouteCalculationFailure([
    super.message = 'No se pudo calcular el tiempo de llegada',
  ]);
}

class DataSourceFailure extends AppFailure {
  const DataSourceFailure(super.message);
}
