import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/config/app_theme.dart';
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
          title: const Row(
            children: [
              Icon(Icons.directions_car_filled_rounded, size: 22),
              SizedBox(width: 10),
              Text('Conductor'),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => _openChat(context),
              icon: const Icon(Icons.chat_bubble_rounded),
              tooltip: 'Abrir chat',
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _exitRole(context),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Salir'),
              ),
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
    if (state.status == DriverLocationStatus.permissionDenied) {
      return Card(
        color: AppColors.dangerSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.danger.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.location_off_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Permiso de ubicación denegado',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                state.message ??
                    'Se necesita acceso a tu ubicación para compartir la posición del vehículo cada 15 segundos con el supervisor.',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: onRetryPermission,
                icon: const Icon(Icons.location_on_rounded, size: 18),
                label: const Text('Solicitar permiso nuevamente'),
              ),
            ],
          ),
        ),
      );
    }

    final pos = state.lastSentPosition;
    final isTracking = state.status == DriverLocationStatus.tracking;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isTracking
                        ? AppColors.tealSoft
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.gps_fixed_rounded,
                    color: isTracking ? AppColors.teal : AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ubicación en tiempo real',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Envío automático cada 15 segundos',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isTracking)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'ACTIVO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.teal,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (state.status == DriverLocationStatus.initializing)
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Solicitando permiso y obteniendo primera ubicación...',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              )
            else if (pos != null) ...[
              Row(
                children: [
                  Expanded(
                    child: _CoordPill(
                      label: 'Latitud',
                      value: pos.point.latitude.toStringAsFixed(5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CoordPill(
                      label: 'Longitud',
                      value: pos.point.longitude.toStringAsFixed(5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.cloud_done_rounded,
                    size: 16,
                    color: AppColors.teal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Posiciones enviadas: ${state.sentCount}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ] else if (state.message != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.dangerSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.message!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              const Text(
                'Esperando primer envío de ubicación...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoordPill extends StatelessWidget {
  final String label;
  final String value;

  const _CoordPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
