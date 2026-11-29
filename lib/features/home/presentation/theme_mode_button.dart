import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/widgets/widgets.dart';

/// Botón de Inicio que alterna entre modo claro y oscuro (luna en claro, sol
/// en oscuro). La primera vez cambia el modo y pregunta si se guarda.
class ThemeModeButton extends ConsumerWidget {
  const ThemeModeButton({super.key});

  Future<void> _onPressed(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(themeModeControllerProvider.notifier);
    final shouldAsk = ref.read(themeModeControllerProvider).shouldAsk;
    final toDark = Theme.of(context).brightness == Brightness.light;
    await controller.toggle(toDark ? Brightness.light : Brightness.dark);
    if (!shouldAsk || !context.mounted) return;

    final modeName = toDark ? 'oscuro' : 'claro';
    final always = await showAppConfirmDialog(
      context,
      title: 'Modo $modeName',
      message:
          '¿Usar el modo $modeName solo en esta sesión o como '
          'predeterminado?',
      confirmLabel: 'Siempre',
      cancelLabel: 'Solo esta sesión',
    );
    // Cerrar el diálogo sin responder cuenta como "Solo esta sesión".
    if (always) {
      await controller.setAlways(toDark ? ThemeMode.dark : ThemeMode.light);
    } else {
      controller.keepForSession();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppIconButton(
      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      tooltip: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
      onPressed: () => _onPressed(context, ref),
    );
  }
}
