import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../braking/application/use_cases/register_braking_use_case.dart';
import '../../../braking/domain/repositories/braking_repository.dart';
import '../../../braking/domain/rules/dangerous_driving_rule.dart';
import '../../../braking/domain/rules/hard_braking_rule.dart';
import '../../../braking/presentation/bloc/driver_braking_cubit.dart';
import '../../../braking/presentation/widgets/accelerometer_panel.dart';
import '../../../chat/domain/entities/message_sender_role.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../session/domain/entities/session_config.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../application/use_cases/request_location_permission_use_case.dart';
import '../../application/use_cases/send_current_position_use_case.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/services/gps_service.dart';
import '../bloc/driver_tracking_cubit.dart';

class DriverPage extends StatelessWidget {
  final SessionConfig sessionConfig;

  const DriverPage({super.key, required this.sessionConfig});

  @override
  Widget build(BuildContext context) {
    final gpsService = context.read<GpsService>();
    final locationRepo = context.read<LocationRepository>();
    final brakingRepo = context.read<BrakingRepository>();
    final chatRepo = context.read<ChatRepository>();
    final sensorFactory = context.read<AccelerometerServiceFactory>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<DriverTrackingCubit>(
          create: (_) => DriverTrackingCubit(
            tripId: sessionConfig.tripId,
            requestPermissionUseCase:
                RequestLocationPermissionUseCase(gpsService),
            sendCurrentPositionUseCase: SendCurrentPositionUseCase(
              gpsService: gpsService,
              locationRepository: locationRepo,
            ),
          )..startTracking(),
        ),
        BlocProvider<DriverBrakingCubit>(
          create: (ctx) => DriverBrakingCubit(
            tripId: sessionConfig.tripId,
            accelerometerService: sensorFactory(sessionConfig.sensorMode),
            registerBrakingUseCase: RegisterBrakingUseCase(
              brakingRepository: brakingRepo,
              chatRepository: chatRepo,
              dangerousDrivingRule: const DangerousDrivingRule(
                window: AppConstants.dangerousBrakingWindow,
              ),
            ),
            hardBrakingRule: const HardBrakingRule(
              threshold: AppConstants.hardBrakingThreshold,
              cooldown: AppConstants.hardBrakingCooldown,
            ),
            currentPositionProvider: () =>
                ctx.read<DriverTrackingCubit>().state.lastSentPosition?.point,
          )..startMonitoring(),
        ),
      ],
      child: _DriverView(sessionConfig: sessionConfig),
    );
  }
}

class _DriverView extends StatelessWidget {
  final SessionConfig sessionConfig;

  const _DriverView({required this.sessionConfig});

  void _exitRole(BuildContext context) {
    context.read<DriverTrackingCubit>().stopTracking();
    context.read<SessionCubit>().exitRole();
    Navigator.of(context).pop();
  }

  void _openChat(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatPage(
          tripId: sessionConfig.tripId,
          currentRole: MessageSenderRole.driver,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _exitRole(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Modo Conductor'),
          actions: [
            IconButton(
              onPressed: () => _openChat(context),
              icon: const Icon(Icons.chat_rounded),
              tooltip: 'Abrir chat',
            ),
            TextButton.icon(
              onPressed: () => _exitRole(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Salir'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BlocBuilder<DriverTrackingCubit, DriverTrackingState>(
              builder: (context, trackingState) {
                return _GpsStatusCard(
                  state: trackingState,
                  onRetryPermission: () =>
                      context.read<DriverTrackingCubit>().startTracking(),
                );
              },
            ),
            const SizedBox(height: 16),
            BlocBuilder<DriverBrakingCubit, DriverBrakingState>(
              builder: (context, brakingState) {
                return AccelerometerPanel(
                  state: brakingState,
                  onSliderChanged: (value) => context
                      .read<DriverBrakingCubit>()
                      .updateSimulatedSlider(value),
                  onSimulateBrake: () =>
                      context.read<DriverBrakingCubit>().simulateHardBrake(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GpsStatusCard extends StatelessWidget {
  final DriverTrackingState state;
  final VoidCallback onRetryPermission;

  const _GpsStatusCard({
    required this.state,
    required this.onRetryPermission,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (state.status == DriverLocationStatus.permissionDenied) {
      return Card(
        elevation: 0,
        color: theme.colorScheme.errorContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_off_rounded,
                      color: theme.colorScheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Permiso de ubicación denegado',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                state.message ??
                    'Se necesita acceso a tu ubicación para compartir la posición del vehículo cada 15 segundos con el supervisor.',
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onRetryPermission,
                icon: const Icon(Icons.location_on_rounded),
                label: const Text('Solicitar permiso nuevamente'),
              ),
            ],
          ),
        ),
      );
    }

    final pos = state.lastSentPosition;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.gps_fixed_rounded,
                  color: state.status == DriverLocationStatus.tracking
                      ? Colors.green.shade700
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ubicación en tiempo real (cada 15 s)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.status == DriverLocationStatus.initializing)
              const Text('Solicitando permiso y obteniendo primera ubicación...')
            else if (pos != null) ...[
              Text(
                'Lat: ${pos.point.latitude.toStringAsFixed(5)}  •  '
                'Lng: ${pos.point.longitude.toStringAsFixed(5)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Posiciones enviadas: ${state.sentCount}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ] else if (state.message != null)
              Text(
                state.message!,
                style: TextStyle(color: theme.colorScheme.error),
              )
            else
              const Text('Esperando primer envío de ubicación...'),
          ],
        ),
      ),
    );
  }
}
