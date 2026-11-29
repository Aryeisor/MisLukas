import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/theme/app_colors.dart';
import 'package:mislukas/features/auth/presentation/login_screen.dart';
import 'package:mislukas/features/auth/presentation/recover_password_screen.dart';
import 'package:mislukas/features/budgets/presentation/budgets_screen.dart';
import 'package:mislukas/features/home/presentation/home_screen.dart';
import 'package:mislukas/features/movements/presentation/history/history_screen.dart';
import 'package:mislukas/features/movements/presentation/new_movement_screen.dart';
import 'package:mislukas/features/profile/presentation/change_password_screen.dart';
import 'package:mislukas/features/profile/presentation/edit_name_screen.dart';
import 'package:mislukas/features/profile/presentation/profile_screen.dart';
import 'package:mislukas/features/reports/presentation/reports_screen.dart';
import 'package:mislukas/features/simulator/presentation/simulator_screen.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_screen.dart';
import '../../helpers/test_database.dart';

/// Prueba de humo: las pantallas se dibujan en modo oscuro, sin errores y
/// con el fondo de la paleta oscura (la revisión visual va en el celular).
void main() {
  final screens = <String, Widget>{
    'Inicio': const HomeScreen(),
    'Reportes': const ReportsScreen(),
    'Simulador': const SimulatorScreen(),
    'Perfil': const ProfileScreen(),
    'Presupuestos': const BudgetsScreen(),
    'Historial': const HistoryScreen(),
    'Nuevo movimiento': const NewMovementScreen(),
    'Nombre': const EditNameScreen(),
    'Cambiar contraseña': const ChangePasswordScreen(),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgetsWithDatabase('$name se dibuja en modo oscuro', (
      tester,
      db,
    ) async {
      await pumpScreen(tester, screen, database: db, dark: true);
      expect(tester.takeException(), isNull);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(
        scaffold.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        AppPalette.dark.background,
      );
    });
  }

  for (final MapEntry(key: name, value: screen) in {
    'Login': const LoginScreen(),
    'Recuperar contraseña': const RecoverPasswordScreen(),
  }.entries) {
    testWidgetsWithDatabase('$name se dibuja en modo oscuro', (
      tester,
      db,
    ) async {
      await pumpScreen(tester, screen, auth: FakeAuthRepository(), dark: true);
      expect(tester.takeException(), isNull);
    }, seed: false);
  }
}
