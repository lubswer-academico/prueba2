import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../tracking/presentation/pages/driver_page.dart';
import '../../../tracking/presentation/pages/supervisor_page.dart';
import '../../domain/entities/app_role.dart';
import '../../domain/entities/sensor_mode.dart';
import '../bloc/session_cubit.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  void _enterAs(BuildContext context, AppRole role) {
    final config = context.read<SessionCubit>().enterRole(role);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => role == AppRole.driver
            ? DriverPage(sessionConfig: config)
            : SupervisorPage(sessionConfig: config),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.local_shipping_rounded,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Logística de Traslado',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selecciona tu rol para iniciar la operación',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  BlocBuilder<SessionCubit, SessionState>(
                    builder: (context, state) {
                      final isSimulated =
                          state.selectedSensorMode == SensorMode.simulated;

                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: SwitchListTile(
                          title: const Text(
                            'Modo de sensor simulado',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            isSimulated
                                ? 'Activo: usarás slider y botón "Simular frenazo".'
                                : 'Inactivo: se usará el acelerómetro real del teléfono.',
                          ),
                          secondary: Icon(
                            isSimulated
                                ? Icons.tune_rounded
                                : Icons.sensors_rounded,
                            color: isSimulated
                                ? Colors.amber.shade800
                                : Colors.teal.shade700,
                          ),
                          value: isSimulated,
                          onChanged: (value) {
                            context.read<SessionCubit>().toggleSensorMode(
                                  value
                                      ? SensorMode.simulated
                                      : SensorMode.real,
                                );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => _enterAs(context, AppRole.driver),
                    icon: const Icon(Icons.directions_car_rounded),
                    label: const Text(
                      'Entrar como conductor',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => _enterAs(context, AppRole.supervisor),
                    icon: const Icon(Icons.map_rounded),
                    label: const Text(
                      'Entrar como supervisor',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
