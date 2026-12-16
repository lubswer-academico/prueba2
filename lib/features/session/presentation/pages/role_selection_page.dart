import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_theme.dart';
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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.navy, AppColors.primary],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            size: 44,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Logística de Traslado',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Monitoreo en tiempo real, telemetría de frenado y comunicación directa',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<SessionCubit, SessionState>(
                    builder: (context, state) {
                      final isSimulated =
                          state.selectedSensorMode == SensorMode.simulated;

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: SwitchListTile(
                            activeThumbColor: AppColors.amber,
                            activeTrackColor: AppColors.amberSoft,
                            title: const Text(
                              'Modo de sensor simulado',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              isSimulated
                                  ? 'Activo: usarás slider y botón "Simular frenazo".'
                                  : 'Inactivo: se usará el acelerómetro real del teléfono.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            secondary: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSimulated
                                    ? AppColors.amberSoft
                                    : AppColors.tealSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isSimulated
                                    ? Icons.tune_rounded
                                    : Icons.sensors_rounded,
                                color: isSimulated
                                    ? AppColors.amber
                                    : AppColors.teal,
                              ),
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
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'SELECCIONA TU ROL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  _RoleActionCard(
                    title: 'Entrar como conductor',
                    subtitle: 'Comparte GPS cada 15 s y monitorea frenazos',
                    icon: Icons.directions_car_filled_rounded,
                    accentColor: AppColors.primary,
                    isPrimary: true,
                    onPressed: () => _enterAs(context, AppRole.driver),
                  ),
                  const SizedBox(height: 12),
                  _RoleActionCard(
                    title: 'Entrar como supervisor',
                    subtitle: 'Mapa en vivo, tiempo de llegada y alertas',
                    icon: Icons.map_rounded,
                    accentColor: AppColors.teal,
                    isPrimary: false,
                    onPressed: () => _enterAs(context, AppRole.supervisor),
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

class _RoleActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _RoleActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: isPrimary
                ? null
                : Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isPrimary
                      ? Colors.white.withValues(alpha: 0.18)
                      : accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isPrimary ? Colors.white : accentColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isPrimary ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isPrimary
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
