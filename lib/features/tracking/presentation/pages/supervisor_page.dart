import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../braking/application/use_cases/watch_dangerous_alerts_use_case.dart';
import '../../../braking/domain/repositories/braking_repository.dart';
import '../../../braking/presentation/bloc/supervisor_alerts_cubit.dart';
import '../../../braking/presentation/widgets/dangerous_driving_banner.dart';
import '../../../chat/domain/entities/message_sender_role.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../session/domain/entities/session_config.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../application/use_cases/get_route_estimate_use_case.dart';
import '../../application/use_cases/watch_vehicle_position_use_case.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/routing_repository.dart';
import '../bloc/supervisor_tracking_cubit.dart';
import '../widgets/route_eta_card.dart';
import '../widgets/supervisor_map_widget.dart';

class SupervisorPage extends StatelessWidget {
  final SessionConfig sessionConfig;

  const SupervisorPage({super.key, required this.sessionConfig});

  @override
  Widget build(BuildContext context) {
    final locationRepo = context.read<LocationRepository>();
    final routingRepo = context.read<RoutingRepository>();
    final brakingRepo = context.read<BrakingRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<SupervisorTrackingCubit>(
          create: (_) => SupervisorTrackingCubit(
            tripId: sessionConfig.tripId,
            watchVehiclePositionUseCase:
                WatchVehiclePositionUseCase(locationRepo),
            getRouteEstimateUseCase: GetRouteEstimateUseCase(routingRepo),
          )..initialize(),
        ),
        BlocProvider<SupervisorAlertsCubit>(
          create: (_) => SupervisorAlertsCubit(
            watchDangerousAlertsUseCase:
                WatchDangerousAlertsUseCase(brakingRepo),
          )..startWatching(sessionConfig.tripId),
        ),
      ],
      child: _SupervisorView(sessionConfig: sessionConfig),
    );
  }
}

class _SupervisorView extends StatelessWidget {
  final SessionConfig sessionConfig;

  const _SupervisorView({required this.sessionConfig});

  void _exitRole(BuildContext context) {
    context.read<SessionCubit>().exitRole();
    Navigator.of(context).pop();
  }

  void _openChat(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatPage(
          tripId: sessionConfig.tripId,
          currentRole: MessageSenderRole.supervisor,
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
              Icon(Icons.map_rounded, size: 22),
              SizedBox(width: 10),
              Text('Supervisor'),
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
        body: Column(
          children: [
            BlocBuilder<SupervisorAlertsCubit, SupervisorAlertsState>(
              builder: (context, alertState) {
                if (alertState.activeAlert == null) {
                  return const SizedBox.shrink();
                }
                return DangerousDrivingBanner(
                  alert: alertState.activeAlert!,
                  onDismiss: () =>
                      context.read<SupervisorAlertsCubit>().dismissAlert(),
                );
              },
            ),
            Expanded(
              child: BlocBuilder<SupervisorTrackingCubit,
                  SupervisorTrackingState>(
                builder: (context, trackingState) {
                  return SupervisorMapWidget(
                    vehiclePosition: trackingState.vehiclePosition,
                    routePoints:
                        trackingState.routeEstimate?.routePoints ?? const [],
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: BlocBuilder<SupervisorTrackingCubit,
                  SupervisorTrackingState>(
                builder: (context, trackingState) {
                  return RouteEtaCard(
                    state: trackingState,
                    onRefresh: () => context
                        .read<SupervisorTrackingCubit>()
                        .refreshRouteEstimate(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
