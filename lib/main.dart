import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/supabase_config.dart';
import 'core/di/app_dependencies.dart';
import 'features/session/presentation/bloc/session_cubit.dart';
import 'features/session/presentation/pages/role_selection_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? initError;
  try {
    await SupabaseConfig.initialize();
  } catch (e) {
    initError = e.toString();
  }

  runApp(LogisticsApp(initError: initError));
}

class LogisticsApp extends StatelessWidget {
  final String? initError;

  const LogisticsApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1565C0),
        brightness: Brightness.light,
      ),
    );

    if (initError != null) {
      return MaterialApp(
        title: 'Logística de Traslado',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.settings_rounded, size: 56),
                  const SizedBox(height: 16),
                  const Text(
                    'Configuración incompleta',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    initError!,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AppDependencies(
      child: BlocProvider<SessionCubit>(
        create: (_) => SessionCubit(),
        child: MaterialApp(
          title: 'Logística de Traslado',
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const RoleSelectionPage(),
        ),
      ),
    );
  }
}
