import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../auth/data/auth_providers.dart';
import '../data/profile_providers.dart';
import '../domain/repositories/profile_repository.dart';

/// Sin conexión al guardar el nombre.
const String editNameOfflineMessage =
    'Necesitas conexión a internet para guardar el cambio.';

/// Error inesperado al guardar el nombre.
const String editNameErrorMessage =
    'No pudimos guardar tu nombre. Intenta de nuevo en un momento.';

/// Estado inmutable de "Nombre" (pantalla 10a).
class EditNameState {
  const EditNameState({
    required this.initialName,
    required this.name,
    required this.email,
    this.isSaving = false,
    this.failure,
    this.saved = false,
  });

  /// Nombre guardado al abrir la pantalla.
  final String initialName;
  final String name;
  final String email;
  final bool isSaving;
  final ProfileUpdateFailure? failure;

  /// El nombre se guardó: la pantalla vuelve al Perfil.
  final bool saved;

  /// Las mismas reglas del registro (core/utils/validators.dart).
  bool get canSave =>
      !isSaving && isValidName(name) && name.trim() != initialName.trim();

  String? get errorMessage => switch (failure) {
    null => null,
    ProfileUpdateFailure.network => editNameOfflineMessage,
    ProfileUpdateFailure.unknown => editNameErrorMessage,
  };

  EditNameState copyWith({
    String? name,
    bool? isSaving,
    ProfileUpdateFailure? Function()? failure,
    bool? saved,
  }) {
    return EditNameState(
      initialName: initialName,
      name: name ?? this.name,
      email: email,
      isSaving: isSaving ?? this.isSaving,
      failure: failure != null ? failure() : this.failure,
      saved: saved ?? this.saved,
    );
  }
}

final editNameViewModelProvider =
    NotifierProvider.autoDispose<EditNameViewModel, EditNameState>(
      EditNameViewModel.new,
    );

/// ViewModel de "Nombre" (RF-44). Guardar necesita conexión; si falla, lo
/// escrito se conserva.
class EditNameViewModel extends Notifier<EditNameState> {
  @override
  EditNameState build() {
    // read y no watch: el nombre guardado no debe borrar lo que se escribe.
    final user = ref.read(currentUserProvider);
    final name = user?.name ?? '';
    return EditNameState(
      initialName: name,
      name: name,
      email: user?.email ?? '',
    );
  }

  void setName(String value) =>
      state = state.copyWith(name: value, failure: () => null);

  Future<void> save() async {
    if (!state.canSave) return;
    state = state.copyWith(isSaving: true, failure: () => null);
    try {
      await ref.read(profileRepositoryProvider).updateName(state.name.trim());
      if (!ref.mounted) return;
      state = state.copyWith(isSaving: false, saved: true);
    } on ProfileUpdateException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isSaving: false, failure: () => error.failure);
    }
  }
}
