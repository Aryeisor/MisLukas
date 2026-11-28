import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/widgets/auth_flow_scaffold.dart';
import '../../auth/presentation/widgets/password_strength_section.dart';
import 'change_password_view_model.dart';

/// "Cambiar contraseña" (pantalla 10b, RF-45). Se abre desde el Perfil. Al
/// terminar vuelve con "Contraseña actualizada"; este celular sigue con
/// sesión y los demás dispositivos la pierden.
class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(changePasswordViewModelProvider);
    final viewModel = ref.read(changePasswordViewModelProvider.notifier);
    final generalError = state.generalError;

    ref.listen(changePasswordViewModelProvider.select((s) => s.done), (
      _,
      done,
    ) {
      if (!done) return;
      AppSnackbar.success(context, 'Contraseña actualizada');
      context.pop();
    });

    return AuthFlowScaffold(
      title: 'Cambiar contraseña',
      bottom: AppPrimaryButton(
        label: state.retrySeconds > 0
            ? 'Intenta de nuevo en ${state.retrySeconds} s'
            : 'Cambiar contraseña',
        isLoading: state.isSubmitting,
        onPressed: state.canSubmit ? viewModel.submit : null,
      ),
      children: [
        if (generalError != null) ...[
          AppBanner(variant: AppBannerVariant.error, title: generalError),
          const SizedBox(height: AppSpacing.lg),
        ],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Contraseña actual',
                isPassword: true,
                enabled: !state.isSubmitting,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                errorText: state.currentPasswordError,
                onChanged: viewModel.setCurrentPassword,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Contraseña nueva',
                isPassword: true,
                enabled: !state.isSubmitting,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                errorText: state.newPasswordError,
                onChanged: viewModel.setNewPassword,
              ),
              if (state.showStrength) ...[
                const SizedBox(height: AppSpacing.md),
                PasswordStrengthSection(password: state.newPassword),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Repetir contraseña nueva',
                isPassword: true,
                enabled: !state.isSubmitting,
                textInputAction: TextInputAction.done,
                errorText: state.confirmError,
                onChanged: viewModel.setConfirmPassword,
                onSubmitted: (_) => viewModel.submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Al cambiarla, cerramos tu sesión en los demás dispositivos. En este '
          'celular seguirás dentro.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
