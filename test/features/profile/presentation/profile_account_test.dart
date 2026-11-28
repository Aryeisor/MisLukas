import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/config/legal_documents.dart';
import 'package:mislukas/core/database/app_database.dart';
import 'package:mislukas/core/widgets/widgets.dart';
import 'package:mislukas/features/auth/domain/auth_failure.dart';
import 'package:mislukas/features/auth/domain/entities/auth_user.dart';
import 'package:mislukas/features/auth/presentation/account_session_controller.dart';
import 'package:mislukas/features/auth/presentation/app_lock/app_lock_controller.dart';
import 'package:mislukas/features/auth/presentation/app_lock/unlock_screen.dart';
import 'package:mislukas/features/profile/data/profile_providers.dart';
import 'package:mislukas/features/profile/domain/repositories/profile_repository.dart';
import 'package:mislukas/features/profile/presentation/change_password_screen.dart';
import 'package:mislukas/features/profile/presentation/change_password_view_model.dart';
import 'package:mislukas/features/profile/presentation/edit_name_screen.dart';
import 'package:mislukas/features/profile/presentation/edit_name_view_model.dart';
import 'package:mislukas/features/profile/presentation/legal/legal_document_screen.dart';
import 'package:mislukas/features/profile/presentation/profile_screen.dart';
import 'package:mislukas/features/profile/presentation/widgets/app_lock_settings_tile.dart';
import 'package:mislukas/features/profile/presentation/widgets/notification_settings_tile.dart';

import '../../../helpers/fake_app_lock.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/pump_screen.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/test_session.dart';

void main() {
  /// Inicia sesión y abre el Perfil.
  Future<(FakeAuthRepository, FakeProfileRepository, TestSession)> openProfile(
    WidgetTester tester,
    AppDatabase db, {
    TestSession? session,
  }) async {
    final auth = FakeAuthRepository();
    final profile = FakeProfileRepository(auth);
    session ??= TestSession();
    await pumpApp(
      tester,
      database: db,
      auth: auth,
      session: session,
      overrides: [profileRepositoryProvider.overrideWithValue(profile)],
    );
    await loginAsDemoUser(tester);
    await openTab(tester, 'Perfil');
    return (auth, profile, session);
  }

  Future<void> tapRow(WidgetTester tester, String title) async {
    final row = find.text(title);
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  Finder input(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label.toUpperCase()),
      matching: find.byType(AppTextField),
    ),
    matching: find.byType(TextField),
  );

  testWidgetsWithDatabase('los grupos del Perfil van en el orden del boceto', (
    tester,
    db,
  ) async {
    // Pantalla alta: la lista construye todos los elementos a la vez.
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(tester, const ProfileScreen(), database: db);

    expect(find.text('Perfil completo en una próxima versión'), findsNothing);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final order = [
      find.byType(SyncStatusBanner),
      find.text('CUENTA'),
      find.text('Nombre'),
      find.text('Cambiar contraseña'),
      find.text('SEGURIDAD'),
      find.byType(AppLockSettingsTile),
      find.text('PREFERENCIAS'),
      find.text('Presupuestos'),
      find.byType(NotificationSettingsTile),
      find.text('PRIVACIDAD Y LEGAL'),
      find.text('Política de tratamiento de datos'),
      find.text('Términos de uso'),
      find.text('Cerrar sesión'),
      find.text('Herramientas de desarrollo'),
      find.text('Eliminar mi cuenta'),
    ];
    for (final finder in order) {
      expect(finder, findsOneWidget);
    }
    for (var i = 1; i < order.length; i++) {
      expect(
        top(order[i]),
        greaterThan(top(order[i - 1])),
        reason: '${order[i]} debe ir después de ${order[i - 1]}',
      );
    }
  });

  group('filas de Cuenta', () {
    Finder chevronOf(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(AppCard)),
      matching: find.byIcon(Icons.chevron_right),
    );

    testWidgetsWithDatabase(
      'la flecha de Nombre y la de Cambiar contraseña quedan en la misma '
      'columna',
      (tester, db) async {
        tester.view.physicalSize = const Size(400, 4000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpScreen(tester, const ProfileScreen(), database: db);

        final name = tester.getTopRight(chevronOf('Nombre')).dx;
        expect(name, tester.getTopRight(chevronOf('Cambiar contraseña')).dx);
        expect(name, tester.getTopRight(chevronOf('Presupuestos')).dx);
      },
    );

    testWidgetsWithDatabase(
      'un nombre de 60 caracteres se corta sin mover la flecha ni desbordar',
      (tester, db) async {
        tester.view.physicalSize = const Size(320, 4000);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final longName = 'Camila ' * 8 + 'Rodr';
        expect(longName.length, 60);
        await pumpScreen(
          tester,
          const ProfileScreen(),
          database: db,
          auth: FakeAuthRepository(
            signedInAs: AuthUser(
              id: testUser.id,
              email: testUser.email,
              name: longName,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final value = find.descendant(
          of: find.ancestor(
            of: find.text('Nombre'),
            matching: find.byType(AppCard),
          ),
          matching: find.text(longName),
        );
        expect(tester.widget<Text>(value).overflow, TextOverflow.ellipsis);
        expect(
          tester.getTopRight(chevronOf('Nombre')).dx,
          tester.getTopRight(chevronOf('Cambiar contraseña')).dx,
        );
      },
    );
  });

  group('Nombre', () {
    testWidgetsWithDatabase(
      'guarda el nombre nuevo y el Perfil lo muestra sin cerrar sesión',
      (tester, db) async {
        final (auth, profile, _) = await openProfile(tester, db);
        await tapRow(tester, 'Nombre');
        expect(find.byType(EditNameScreen), findsOneWidget);
        expect(find.text('Camila Rodríguez'), findsOneWidget);
        expect(find.text('camila@ejemplo.com'), findsOneWidget);
        final emailField = tester.widget<TextField>(
          input('Correo electrónico'),
        );
        expect(emailField.enabled, isFalse);
        final lock = find.descendant(
          of: find.ancestor(
            of: find.text('CORREO ELECTRÓNICO'),
            matching: find.byType(AppTextField),
          ),
          matching: find.byIcon(Icons.lock_outline),
        );
        expect(lock, findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Correo electrónico')),
          matchesSemantics(
            label: 'Correo electrónico',
            value: 'camila@ejemplo.com',
            hint: 'No editable',
            isReadOnly: true,
          ),
        );
        // Tocarlo no lo enfoca ni abre el teclado.
        await tester.tap(input('Correo electrónico'), warnIfMissed: false);
        await tester.pump();
        expect(tester.testTextInput.isVisible, isFalse);
        expect(
          tester.widget<EditableText>(
            find.descendant(
              of: input('Correo electrónico'),
              matching: find.byType(EditableText),
            ),
          ).focusNode.hasFocus,
          isFalse,
        );

        final save = find.widgetWithText(AppPrimaryButton, 'Guardar');
        expect(tester.widget<AppPrimaryButton>(save).onPressed, isNull);

        await tester.enterText(input('Nombre'), 'Camila Andrea');
        await tester.pump();
        await tester.tap(save);
        await tester.pumpAndSettle();

        expect(profile.savedNames, ['Camila Andrea']);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.text('Nombre actualizado'), findsOneWidget);
        // La fila "Nombre" ya muestra el nuevo (la cabecera quedó arriba).
        expect(find.text('Camila Andrea'), findsWidgets);
        expect(auth.currentUser?.name, 'Camila Andrea');
      },
    );

    testWidgetsWithDatabase('sin conexión avisa y conserva lo escrito', (
      tester,
      db,
    ) async {
      final (_, profile, _) = await openProfile(tester, db);
      profile.nextFailure = ProfileUpdateFailure.network;
      await tapRow(tester, 'Nombre');
      await tester.enterText(input('Nombre'), 'Camila Andrea');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppPrimaryButton, 'Guardar'));
      await tester.pumpAndSettle();

      expect(find.byType(EditNameScreen), findsOneWidget);
      expect(find.text(editNameOfflineMessage), findsOneWidget);
      expect(find.text('Camila Andrea'), findsOneWidget);
    });
  });

  group('Cambiar contraseña', () {
    Future<void> fillAndSubmit(WidgetTester tester) async {
      await tester.enterText(input('Contraseña actual'), 'Clave123*');
      await tester.enterText(input('Contraseña nueva'), 'Nueva456#');
      await tester.enterText(input('Repetir contraseña nueva'), 'Nueva456#');
      await tester.pump();
      final button = find.widgetWithText(
        AppPrimaryButton,
        'Cambiar contraseña',
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgetsWithDatabase(
      'cambia la contraseña, cierra las otras sesiones y sigue en el Perfil',
      (tester, db) async {
        final (auth, _, session) = await openProfile(tester, db);
        await tapRow(tester, 'Cambiar contraseña');
        expect(find.byType(ChangePasswordScreen), findsOneWidget);
        expect(find.byType(AppPasswordStrength), findsNothing);

        await fillAndSubmit(tester);

        expect(auth.calls, contains('changePassword'));
        expect(auth.otherSessionsSignOuts, 1);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.text('Contraseña actualizada'), findsOneWidget);
        expect(auth.currentUser, testUser);
        expect(session.wiper.wipes, 0);
      },
    );

    testWidgetsWithDatabase('con la contraseña actual errónea no sale', (
      tester,
      db,
    ) async {
      final (auth, _, _) = await openProfile(tester, db);
      await tapRow(tester, 'Cambiar contraseña');
      auth.failNext(AuthFailure.invalidCredentials);

      await fillAndSubmit(tester);

      expect(find.byType(ChangePasswordScreen), findsOneWidget);
      expect(find.text(wrongCurrentPasswordMessage), findsOneWidget);
      // Termina la espera de 1 s para no dejar el temporizador pendiente.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgetsWithDatabase(
      'con "Ingresar con huella, rostro o PIN" activo no bloquea la app ni '
      'deja la sesión en espera',
      (tester, db) async {
        final session = TestSession(
          appLockStore: MemoryAppLockStore(enabled: true),
          authenticator: FakeDeviceAuthenticator(hasLock: true),
        );
        final (auth, _, _) = await openProfile(tester, db, session: session);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProfileScreen)),
        );
        expect(container.read(appLockProvider).enabled, isTrue);
        expect(container.read(appLockProvider).locked, isFalse);

        await tapRow(tester, 'Cambiar contraseña');
        await fillAndSubmit(tester);

        expect(auth.otherSessionsSignOuts, 1);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.byType(UnlockScreen), findsNothing);
        final lock = container.read(appLockProvider);
        expect(lock.enabled, isTrue);
        expect(lock.locked, isFalse);
        expect(session.appLockStore.enabled, isTrue);
        expect(session.store.parkedUser, isNull);
        expect(session.store.owner, testUser.id);
        expect(
          container.read(accountSessionProvider),
          AccountSessionStatus.ready,
        );
      },
    );
  });

  testWidgetsWithDatabase('Privacidad y legal abre la política y los términos', (
    tester,
    db,
  ) async {
    await openProfile(tester, db);
    for (final (row, document) in [
      ('Política de tratamiento de datos', LegalDocument.policy),
      ('Términos de uso', LegalDocument.terms),
    ]) {
      await tapRow(tester, row);
      final screen = find.byType(LegalDocumentScreen);
      expect(tester.widget<LegalDocumentScreen>(screen).document, document);
      expect(find.textContaining('Versión 1 · vigente desde'), findsOneWidget);
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
    }
  });

  group('sin overflow en 320 x 640 con texto al 130%', () {
    testWidgetsWithDatabase('Nombre', (tester, db) async {
      useSmallScreen(tester);
      await pumpScreen(tester, const EditNameScreen(), database: db);
      await expectNoOverflowWhileScrolling(tester);
    });

    testWidgetsWithDatabase('Cambiar contraseña con los requisitos', (
      tester,
      db,
    ) async {
      useSmallScreen(tester);
      await pumpScreen(tester, const ChangePasswordScreen(), database: db);
      await tester.enterText(input('Contraseña nueva'), 'abc');
      await tester.pump();
      expect(find.byType(AppPasswordStrength), findsOneWidget);
      await expectNoOverflowWhileScrolling(tester);
    });
  });
}
