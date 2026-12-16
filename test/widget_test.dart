import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prueba2/features/session/presentation/bloc/session_cubit.dart';
import 'package:prueba2/features/session/presentation/pages/role_selection_page.dart';

void main() {
  testWidgets('Role selection screen displays role buttons and sensor switch',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<SessionCubit>(
        create: (_) => SessionCubit(),
        child: const MaterialApp(
          home: RoleSelectionPage(),
        ),
      ),
    );

    expect(find.text('Entrar como conductor'), findsOneWidget);
    expect(find.text('Entrar como supervisor'), findsOneWidget);
    expect(find.text('Modo de sensor simulado'), findsOneWidget);
  });
}
