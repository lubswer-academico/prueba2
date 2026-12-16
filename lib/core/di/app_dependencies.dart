import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../../features/braking/domain/repositories/braking_repository.dart';
import '../../features/braking/domain/services/accelerometer_service.dart';
import '../../features/braking/infrastructure/repositories/supabase_braking_repository.dart';
import '../../features/braking/infrastructure/services/real_accelerometer_service.dart';
import '../../features/braking/infrastructure/services/simulated_accelerometer_service.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/infrastructure/repositories/supabase_chat_repository.dart';
import '../../features/session/domain/entities/sensor_mode.dart';
import '../../features/tracking/domain/repositories/location_repository.dart';
import '../../features/tracking/domain/repositories/routing_repository.dart';
import '../../features/tracking/domain/services/gps_service.dart';
import '../../features/tracking/infrastructure/repositories/osrm_routing_repository.dart';
import '../../features/tracking/infrastructure/repositories/supabase_location_repository.dart';
import '../../features/tracking/infrastructure/services/geolocator_gps_service.dart';
import '../config/supabase_config.dart';

/// Factory abstraction to create the appropriate accelerometer service
/// for the active session's [SensorMode].
typedef AccelerometerServiceFactory = AccelerometerService Function(
  SensorMode mode,
);

/// Composition root providing all domain contracts via `RepositoryProvider`.
class AppDependencies extends StatelessWidget {
  final Widget child;

  const AppDependencies({super.key, required this.child});

  static AccelerometerService _createAccelerometerService(SensorMode mode) {
    switch (mode) {
      case SensorMode.real:
        return RealAccelerometerService();
      case SensorMode.simulated:
        return SimulatedAccelerometerService();
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = SupabaseConfig.client;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BrakingRepository>(
          create: (_) => SupabaseBrakingRepository(supabase),
        ),
        RepositoryProvider<LocationRepository>(
          create: (_) => SupabaseLocationRepository(supabase),
        ),
        RepositoryProvider<RoutingRepository>(
          create: (_) => OsrmRoutingRepository(httpClient: http.Client()),
        ),
        RepositoryProvider<ChatRepository>(
          create: (_) => SupabaseChatRepository(supabase),
        ),
        RepositoryProvider<GpsService>(
          create: (_) => GeolocatorGpsService(),
        ),
        RepositoryProvider<AccelerometerServiceFactory>(
          create: (_) => _createAccelerometerService,
        ),
      ],
      child: child,
    );
  }
}
