/// Datos de la cuenta que el usuario puede cambiar desde el Perfil (RF-44).
/// Dart puro.
///
/// Los métodos lanzan solo [ProfileUpdateException].
abstract interface class ProfileRepository {
  /// Guarda [name] (ya validado y sin espacios en los extremos) en el perfil
  /// del servidor y en la sesión, para que toda la app lo muestre sin cerrar
  /// sesión.
  Future<void> updateName(String name);
}

/// Por qué no se pudo guardar el cambio.
enum ProfileUpdateFailure {
  /// Sin conexión o el servidor no respondió.
  network,

  /// Cualquier otro error.
  unknown,
}

class ProfileUpdateException implements Exception {
  const ProfileUpdateException(this.failure);

  final ProfileUpdateFailure failure;

  @override
  String toString() => 'ProfileUpdateException(${failure.name})';
}
