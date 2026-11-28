import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/widgets/auth_flow_scaffold.dart';
import 'edit_name_view_model.dart';

/// "Nombre" (pantalla 10a, RF-44). Se abre desde el Perfil. Al guardar vuelve
/// con "Nombre actualizado".
class EditNameScreen extends ConsumerStatefulWidget {
  const EditNameScreen({super.key});

  @override
  ConsumerState<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends ConsumerState<EditNameScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final state = ref.read(editNameViewModelProvider);
    _name = TextEditingController(text: state.name);
    _email = TextEditingController(text: state.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editNameViewModelProvider);
    final viewModel = ref.read(editNameViewModelProvider.notifier);

    ref.listen(editNameViewModelProvider.select((s) => s.saved), (_, saved) {
      if (!saved) return;
      AppSnackbar.success(context, 'Nombre actualizado');
      context.pop();
    });

    return AuthFlowScaffold(
      title: 'Nombre',
      description:
          'Así te saludamos en MisLukas. Tu correo no se puede cambiar.',
      bottom: AppPrimaryButton(
        label: 'Guardar',
        isLoading: state.isSaving,
        onPressed: state.canSave ? viewModel.save : null,
      ),
      children: [
        AppTextField(
          label: 'Nombre',
          controller: _name,
          maxLength: nameMaxLength,
          enabled: !state.isSaving,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.name],
          errorText: state.errorMessage,
          onChanged: viewModel.setName,
          onSubmitted: (_) => viewModel.save(),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: 'Correo electrónico',
          controller: _email,
          enabled: false,
          suffixIcon: Icons.lock_outline,
        ),
      ],
    );
  }
}
