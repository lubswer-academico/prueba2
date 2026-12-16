import 'package:flutter/material.dart';

import '../bloc/supervisor_tracking_cubit.dart';

class RouteEtaCard extends StatelessWidget {
  final SupervisorTrackingState state;
  final VoidCallback onRefresh;

  const RouteEtaCard({
    super.key,
    required this.state,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildBody(context, theme),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
    if (state.vehiclePosition == null) {
      return Row(
        children: [
          Icon(Icons.location_searching_rounded,
              color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Esperando la primera ubicación del conductor para calcular distancia y tiempo de llegada...',
            ),
          ),
        ],
      );
    }

    if (state.routeStatus == RouteEstimateStatus.loading) {
      return const Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          SizedBox(width: 14),
          Text('Calculando ruta y tiempo estimado de llegada...'),
        ],
      );
    }

    if (state.routeStatus == RouteEstimateStatus.error) {
      return Row(
        children: [
          Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.routeErrorMessage ??
                  'No se pudo calcular el tiempo de llegada',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.error,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: onRefresh,
            child: const Text('Reintentar'),
          ),
        ],
      );
    }

    final estimate = state.routeEstimate;
    if (estimate == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Listo para consultar ruta por carretera'),
          FilledButton.tonalIcon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Actualizar'),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tiempo estimado de llegada',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.schedule_rounded,
                      size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '${estimate.durationMinutes} min',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.route_rounded,
                      size: 20, color: theme.colorScheme.secondary),
                  const SizedBox(width: 6),
                  Text(
                    '${estimate.distanceKm.toStringAsFixed(1)} km',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Actualizar'),
        ),
      ],
    );
  }
}
