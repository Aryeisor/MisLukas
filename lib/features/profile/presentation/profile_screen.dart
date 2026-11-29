import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/legal_documents.dart';
import '../../../core/database/seed/demo_seed.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/utils_providers.dart';
import '../../../core/widgets/dev/demo_data_actions.dart';
import '../../../core/widgets/dev/receipt_cipher_benchmark_action.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/app_lock/app_lock_controller.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/sign_out_messages.dart';
import '../../auth/presentation/widgets/sign_out_dialog.dart';
import 'profile_view_model.dart';
import 'widgets/app_lock_settings_tile.dart';
import 'widgets/appearance_settings_tile.dart';
import 'widgets/notification_settings_tile.dart';

/// Perfil (pantalla 10, docs/05 §5.2): datos del usuario, estado de la
/// sincronización y los grupos Cuenta, Seguridad, Preferencias y Privacidad y
/// legal; al final, cerrar sesión y eliminar la cuenta.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    ref.listen(profileViewModelProvider.select((s) => s.signOutFailure), (
      _,
      failure,
    ) {
      if (failure != null) AppSnackbar.error(context, authMessageFor(failure));
    });

    // Quedaron cambios sin enviar: se pierden si cierra sesión (docs/08
    // §8.8.4).
    ref.listen(profileViewModelProvider.select((s) => s.unsyncedOnSignOut), (
      _,
      count,
    ) async {
      if (count == null) return;
      final confirmed = await showAppConfirmDialog(
        context,
        title: unsyncedSignOutTitle,
        message: unsyncedSignOutMessage(count),
        confirmLabel: 'Cerrar sesión',
        destructive: true,
      );
      if (confirmed) {
        await viewModel.signOut(force: true);
      } else {
        viewModel.keepSession();
      }
    });

    Future<void> confirmSignOut() async {
      final choice = await showSignOutDialog(
        context,
        canKeepSession: ref.read(appLockProvider).canKeepSession,
      );
      switch (choice) {
        case SignOutChoice.keep:
          await viewModel.park();
        case SignOutChoice.wipe:
          await viewModel.signOut();
        case SignOutChoice.cancel:
          break;
      }
    }

    Future<void> confirmDeleteAccount() async {
      final confirmed = await showAppConfirmDialog(
        context,
        title: '¿Eliminar tu cuenta?',
        message:
            'Se borrarán para siempre tus movimientos, presupuestos y '
            'recibos, en este celular y en la nube. Esta acción no se puede '
            'deshacer.',
        confirmLabel: 'Continuar',
        destructive: true,
      );
      if (confirmed && context.mounted) {
        await context.push(AppRoutes.deleteAccount);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.screenPadding,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          children: [
            Semantics(
              header: true,
              child: Text('Perfil', style: textTheme.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              child: Column(
                children: [
                  AppAvatar(initials: state.initials),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    state.fullName,
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs / 2),
                  Text(
                    state.email,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SyncStatusBanner(),
            const _GroupHeader('Cuenta'),
            _LinkTile(
              icon: Icons.person_outline,
              title: 'Nombre',
              value: state.fullName,
              onTap: () => context.push(AppRoutes.editName),
            ),
            const SizedBox(height: AppSpacing.sm),
            _LinkTile(
              icon: Icons.lock_outline,
              title: 'Cambiar contraseña',
              onTap: () => context.push(AppRoutes.changePassword),
            ),
            const _GroupHeader('Seguridad'),
            const AppLockSettingsTile(),
            const _GroupHeader('Preferencias'),
            _LinkTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Presupuestos',
              onTap: () => context.push(AppRoutes.budgets),
            ),
            const SizedBox(height: AppSpacing.sm),
            const NotificationSettingsTile(),
            const SizedBox(height: AppSpacing.sm),
            const AppearanceSettingsTile(),
            const _GroupHeader('Privacidad y legal'),
            _LinkTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Política de tratamiento de datos',
              onTap: () => context.push(
                AppRoutes.legalDocumentWith(LegalDocument.policy),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _LinkTile(
              icon: Icons.description_outlined,
              title: 'Términos de uso',
              onTap: () => context.push(
                AppRoutes.legalDocumentWith(LegalDocument.terms),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppSecondaryButton(
              label: state.isSigningOut ? 'Cerrando sesión…' : 'Cerrar sesión',
              icon: Icons.logout,
              onPressed: state.isSigningOut ? null : confirmSignOut,
            ),
            // Solo en modo desarrollo; en publicación no ocupa espacio.
            if (ref.watch(demoToolsEnabledProvider)) ...[
              const SizedBox(height: AppSpacing.xl),
              const DemoDataActions(),
            ],
            // También en --profile, para medir en un celular real. Con
            // kReleaseMode constante, el compilador la quita de la versión de
            // publicación.
            if (!kReleaseMode &&
                ref.watch(receiptBenchmarkEnabledProvider)) ...[
              const SizedBox(height: AppSpacing.xl),
              const ReceiptCipherBenchmarkAction(),
            ],
            // Al final y en rojo: fácil de encontrar, difícil de tocar por
            // error (docs/05 pantalla 10).
            const SizedBox(height: AppSpacing.xl),
            AppSecondaryButton(
              label: 'Eliminar mi cuenta',
              icon: Icons.delete_forever_outlined,
              destructive: true,
              onPressed: state.isSigningOut ? null : confirmDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }
}

/// Título de un grupo del Perfil, en mayúsculas ("CUENTA").
class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
      child: Semantics(header: true, child: AppFieldLabel(title)),
    );
  }
}

/// Fila del Perfil que abre otra pantalla: ícono, título, valor opcional
/// ("Camila Rodríguez") y flecha.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final value = this.value;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          // El título ocupa lo que sobra y el grupo valor + flecha va al
          // final: la flecha queda en la misma columna en todas las filas.
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                Icon(icon, color: context.palette.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(title, style: textTheme.titleSmall)),
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  // El valor nunca le quita al título más de la mitad.
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (value != null && value.isNotEmpty) ...[
                        Flexible(
                          child: Text(
                            value,
                            style: textTheme.bodySmall?.copyWith(
                              color: context.palette.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Icon(
                        Icons.chevron_right,
                        color: context.palette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de estado de la sincronización (docs/05 pantalla 10, RF-47):
/// "Datos sincronizados hace 5 min" o "Sin conexión, 3 cambios pendientes".
class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncControllerProvider);
    final pending = sync.pendingCount;

    if (sync.rejectedCount > 0) {
      final count = sync.rejectedCount;
      return AppBanner(
        variant: AppBannerVariant.error,
        title: count == 1
            ? '1 cambio no se pudo sincronizar'
            : '$count cambios no se pudieron sincronizar',
        description: 'Los volveremos a intentar más tarde.',
      );
    }
    if (sync.isOffline) {
      return AppBanner(
        icon: Icons.cloud_off_outlined,
        title: pending > 0
            ? 'Sin conexión, ${changesLabel(pending)} '
                  '${pending == 1 ? 'pendiente' : 'pendientes'}'
            : 'Sin conexión',
        description: 'Tus cambios se guardarán en el celular.',
      );
    }
    if (pending > 0) {
      return AppBanner(
        icon: Icons.cloud_upload_outlined,
        title:
            '${changesLabel(pending)} ${pending == 1 ? 'pendiente' : 'pendientes'}',
        description: sync.isSyncing
            ? 'Sincronizando…'
            : 'Se enviarán cuando haya conexión.',
      );
    }
    final last = sync.lastSyncedAt;
    if (last != null) {
      return AppBanner(
        variant: AppBannerVariant.success,
        icon: Icons.cloud_done_outlined,
        title:
            'Datos sincronizados '
            '${DateLabels.timeAgo(last, ref.watch(clockProvider).now())}',
      );
    }
    return AppBanner(
      icon: Icons.cloud_queue_outlined,
      title: sync.isSyncing
          ? 'Sincronizando…'
          : 'Tus datos están en el celular',
      description: sync.isSyncing
          ? null
          : 'Se sincronizan solos cuando hay conexión.',
    );
  }
}
