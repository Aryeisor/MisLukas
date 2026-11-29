import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import '../../../../core/widgets/widgets.dart';

/// Fila "Apariencia" del Perfil: Automático (el del celular), Claro u Oscuro.
/// Siempre guarda la elección.
class AppearanceSettingsTile extends ConsumerWidget {
  const AppearanceSettingsTile({super.key});

  static const _labels = {
    ThemeMode.system: 'Automático',
    ThemeMode.light: 'Claro',
    ThemeMode.dark: 'Oscuro',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeControllerProvider.select((s) => s.mode));
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contrast, color: context.palette.textSecondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Apariencia', style: textTheme.titleSmall),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Chips y no pestañas: con texto grande pasan a otra línea.
          AppChipGroup<ThemeMode>(
            options: _labels.keys.toList(),
            selected: mode,
            labelBuilder: (m) => _labels[m]!,
            onSelected: (m) =>
                ref.read(themeModeControllerProvider.notifier).setAlways(m),
          ),
        ],
      ),
    );
  }
}
