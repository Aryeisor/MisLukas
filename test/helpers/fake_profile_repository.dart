import 'package:mislukas/features/auth/domain/entities/auth_user.dart';
import 'package:mislukas/features/profile/domain/repositories/profile_repository.dart';

import 'fake_auth_repository.dart';

/// Perfil del servidor en memoria. Al guardar el nombre actualiza la sesión
/// de [auth], como los metadatos de Supabase Auth (userUpdated).
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this.auth);

  final FakeAuthRepository auth;

  /// Nombres guardados, en orden.
  final List<String> savedNames = [];

  /// Fallo de la siguiente llamada.
  ProfileUpdateFailure? nextFailure;

  @override
  Future<void> updateName(String name) async {
    await Future<void>.delayed(Duration.zero);
    final failure = nextFailure;
    if (failure != null) {
      nextFailure = null;
      throw ProfileUpdateException(failure);
    }
    savedNames.add(name);
    final user = auth.currentUser!;
    auth.setSession(AuthUser(id: user.id, email: user.email, name: name));
  }
}
