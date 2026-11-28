import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/features/auth/data/auth_providers.dart';
import 'package:mislukas/features/auth/domain/auth_failure.dart';
import 'package:mislukas/features/auth/presentation/auth_messages.dart';
import 'package:mislukas/features/profile/presentation/change_password_view_model.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository(signedInAs: testUser);
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    container.listen(changePasswordViewModelProvider, (_, _) {});
  });

  ChangePasswordState state() => container.read(changePasswordViewModelProvider);
  ChangePasswordViewModel viewModel() =>
      container.read(changePasswordViewModelProvider.notifier);

  void fill({
    String current = 'Clave123*',
    String newPassword = 'Nueva456#',
    String? confirm,
  }) {
    viewModel()
      ..setCurrentPassword(current)
      ..setNewPassword(newPassword)
      ..setConfirmPassword(confirm ?? newPassword);
  }

  test('con todo correcto cambia la contraseña, cierra las otras sesiones y '
      'conserva esta', () async {
    fill();
    expect(state().canSubmit, isTrue);

    await viewModel().submit();

    expect(auth.calls, ['changePassword']);
    expect(auth.otherSessionsSignOuts, 1);
    expect(auth.currentUser, testUser);
    expect(auth.calls, isNot(contains('updatePassword')));
    expect(auth.calls, isNot(contains('signOut')));
    expect(state().done, isTrue);
    // No se conservan las contraseñas.
    expect(state().currentPassword, isEmpty);
    expect(state().newPassword, isEmpty);
  });

  test('con la contraseña actual errónea lo dice en su campo y espera', () async {
    fill();
    auth.failNext(AuthFailure.invalidCredentials);
    await viewModel().submit();

    expect(state().done, isFalse);
    expect(state().currentPasswordError, wrongCurrentPasswordMessage);
    expect(wrongCurrentPasswordMessage, 'La contraseña actual no es correcta.');
    expect(state().generalError, isNull);
    expect(auth.otherSessionsSignOuts, 0);
    // La misma espera del login: 1 s después del primer fallo.
    expect(state().retrySeconds, 1);
    expect(state().canSubmit, isFalse);
    // Al corregirla se quita el error.
    viewModel().setCurrentPassword('Clave123**');
    expect(state().currentPasswordError, isNull);
  });

  test('la nueva igual a la actual no se puede enviar', () async {
    fill(newPassword: 'Clave123*');
    expect(state().newPasswordError, sameNewPasswordMessage);
    expect(
      sameNewPasswordMessage,
      'La nueva contraseña debe ser distinta de la actual.',
    );
    expect(state().canSubmit, isFalse);
    await viewModel().submit();
    expect(auth.calls, isEmpty);
  });

  test('si el servidor dice que es igual, lo muestra en la nueva', () async {
    fill();
    auth.failNext(AuthFailure.samePassword);
    await viewModel().submit();
    expect(state().newPasswordError, sameNewPasswordMessage);
    expect(state().generalError, isNull);
  });

  test('una contraseña débil o común no se puede enviar', () async {
    fill(newPassword: 'clave123');
    expect(state().canSubmit, isFalse);
    expect(state().showStrength, isTrue);

    fill(newPassword: 'Password1!');
    expect(state().newPasswordError, commonPasswordMessage);
    expect(state().canSubmit, isFalse);

    fill(newPassword: 'A1*${'a' * 70}');
    expect(state().newPasswordError, passwordTooLongMessage);
    expect(state().canSubmit, isFalse);

    await viewModel().submit();
    expect(auth.calls, isEmpty);
  });

  test('si no coinciden no se puede enviar', () async {
    fill(confirm: 'Nueva456%');
    expect(state().confirmError, passwordsDoNotMatchMessage);
    expect(passwordsDoNotMatchMessage, 'Las contraseñas no coinciden.');
    expect(state().canSubmit, isFalse);
    await viewModel().submit();
    expect(auth.calls, isEmpty);
  });

  test('sin conexión avisa, no espera y conserva lo escrito', () async {
    fill();
    auth.failNext(AuthFailure.network);
    await viewModel().submit();

    expect(state().generalError, changePasswordOfflineMessage);
    expect(
      changePasswordOfflineMessage,
      'Necesitas conexión a internet para cambiar la contraseña.',
    );
    expect(state().retrySeconds, 0);
    expect(state().newPassword, 'Nueva456#');
    expect(state().canSubmit, isTrue);
    expect(auth.currentUser, testUser);
  });
}
