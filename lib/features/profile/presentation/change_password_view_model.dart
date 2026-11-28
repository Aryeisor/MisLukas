import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/domain/auth_failure.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/countdown.dart';
import '../../auth/presentation/login_view_model.dart';

/// La contraseña actual escrita no es la de la cuenta.
const String wrongCurrentPasswordMessage =
    'La contraseña actual no es correcta.';

/// La contraseña nueva es igual a la actual.
const String sameNewPasswordMessage =
    'La nueva contraseña debe ser distinta de la actual.';

/// La confirmación no coincide con la contraseña nueva.
const String passwordsDoNotMatchMessage = 'Las contraseñas no coinciden.';

/// Sin conexión al cambiar la contraseña.
const String changePasswordOfflineMessage =
    'Necesitas conexión a internet para cambiar la contraseña.';

/// Estado inmutable de "Cambiar contraseña" (pantalla 10b).
class ChangePasswordState {
  const ChangePasswordState({
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.isSubmitting = false,
    this.failure,
    this.retrySeconds = 0,
    this.done = false,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;
  final bool isSubmitting;

  /// Error del último intento; null si no hubo error.
  final AuthFailure? failure;

  /// Espera después de una contraseña actual errónea, como en el login.
  final int retrySeconds;

  /// La contraseña se cambió: la pantalla vuelve al Perfil.
  final bool done;

  bool get showStrength => newPassword.isNotEmpty;

  /// Error bajo la contraseña actual.
  String? get currentPasswordError =>
      failure == AuthFailure.invalidCredentials
      ? wrongCurrentPasswordMessage
      : null;

  /// Errores de la contraseña nueva que no muestra la lista de requisitos;
  /// las mismas reglas del registro.
  String? get newPasswordError {
    if (newPassword.length > passwordMaxLength) return passwordTooLongMessage;
    if (newPassword.isNotEmpty && newPassword == currentPassword) {
      return sameNewPasswordMessage;
    }
    if (failure == AuthFailure.samePassword) return sameNewPasswordMessage;
    if (PasswordRequirements.check(newPassword).allMet &&
        isCommonPassword(newPassword)) {
      return commonPasswordMessage;
    }
    return null;
  }

  String? get confirmError =>
      confirmPassword.isNotEmpty && confirmPassword != newPassword
      ? passwordsDoNotMatchMessage
      : null;

  /// Errores que no son de un campo: sin conexión, demasiados intentos, etc.
  String? get generalError => switch (failure) {
    null || AuthFailure.invalidCredentials || AuthFailure.samePassword => null,
    AuthFailure.network => changePasswordOfflineMessage,
    final AuthFailure other => authMessageFor(other),
  };

  bool get canSubmit =>
      currentPassword.isNotEmpty &&
      isAcceptablePassword(newPassword) &&
      newPassword != currentPassword &&
      confirmPassword == newPassword &&
      !isSubmitting &&
      retrySeconds == 0;

  ChangePasswordState copyWith({
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    bool? isSubmitting,
    AuthFailure? Function()? failure,
    int? retrySeconds,
    bool? done,
  }) {
    return ChangePasswordState(
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: failure != null ? failure() : this.failure,
      retrySeconds: retrySeconds ?? this.retrySeconds,
      done: done ?? this.done,
    );
  }
}

final changePasswordViewModelProvider =
    NotifierProvider.autoDispose<ChangePasswordViewModel, ChangePasswordState>(
      ChangePasswordViewModel.new,
    );

/// ViewModel de "Cambiar contraseña" (RF-45). Verifica la contraseña actual,
/// cierra las sesiones de los demás dispositivos y guarda la nueva; este
/// celular sigue con sesión. No usa `updatePassword`, que es de la
/// recuperación y cierra la sesión en todos lados (RF-10).
class ChangePasswordViewModel extends Notifier<ChangePasswordState> {
  int _failedAttempts = 0;
  Countdown? _countdown;

  @override
  ChangePasswordState build() {
    ref.onDispose(() => _countdown?.cancel());
    return const ChangePasswordState();
  }

  void setCurrentPassword(String value) =>
      state = state.copyWith(currentPassword: value, failure: () => null);

  void setNewPassword(String value) =>
      state = state.copyWith(newPassword: value, failure: () => null);

  void setConfirmPassword(String value) =>
      state = state.copyWith(confirmPassword: value, failure: () => null);

  Future<void> submit() async {
    if (!state.canSubmit) return;
    state = state.copyWith(isSubmitting: true, failure: () => null);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: state.currentPassword,
            newPassword: state.newPassword,
          );
      if (!ref.mounted) return;
      // Las contraseñas ya no hacen falta: no se conservan en el estado.
      state = const ChangePasswordState(done: true);
    } on AuthFailureException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isSubmitting: false, failure: () => error.failure);
      // Las mismas esperas crecientes del login (docs/08 §8.2.1).
      if (error.failure == AuthFailure.invalidCredentials ||
          error.failure == AuthFailure.rateLimited) {
        _failedAttempts++;
        (_countdown ??= Countdown((remaining) {
          if (ref.mounted) state = state.copyWith(retrySeconds: remaining);
        })).start(loginRetryDelaySeconds(_failedAttempts));
      }
    }
  }
}
