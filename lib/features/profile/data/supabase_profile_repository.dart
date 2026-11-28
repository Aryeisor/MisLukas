import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/data/supabase_auth_repository.dart';
import '../domain/repositories/profile_repository.dart';

/// [ProfileRepository] con Supabase. El nombre vive en dos lugares:
/// `perfiles.nombre` (supabase/migrations/006: RLS por id = auth.uid() y
/// grant de update solo sobre nombre, con check de 1 a 60 caracteres) y los
/// metadatos de Supabase Auth, de donde lo lee la sesión (`AuthUser.name`).
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  static const Duration _timeout = Duration(seconds: 30);

  /// Primero la tabla, que valida el nombre en el servidor; después los
  /// metadatos, que emiten userUpdated y actualizan la sesión en la app. Si el
  /// segundo paso falla, repetir es seguro: los dos guardan el mismo valor.
  @override
  Future<void> updateName(String name) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const ProfileUpdateException(ProfileUpdateFailure.unknown);
      }
      final updated = await _client
          .from('perfiles')
          .update({'nombre': name})
          .eq('id', userId)
          .select('id')
          .timeout(_timeout);
      // RLS no da error si no encuentra la fila: la actualización no ocurrió.
      if (updated.isEmpty) {
        throw const ProfileUpdateException(ProfileUpdateFailure.unknown);
      }
      await _client.auth
          .updateUser(
            UserAttributes(
              data: {SupabaseAuthRepository.nameMetadataKey: name},
            ),
          )
          .timeout(_timeout);
    } on ProfileUpdateException {
      rethrow;
    } on AuthRetryableFetchException catch (error) {
      // Sin código HTTP la solicitud no llegó al servidor.
      throw ProfileUpdateException(
        error.statusCode == null
            ? ProfileUpdateFailure.network
            : ProfileUpdateFailure.unknown,
      );
    } on PostgrestException {
      throw const ProfileUpdateException(ProfileUpdateFailure.unknown);
    } on AuthException {
      throw const ProfileUpdateException(ProfileUpdateFailure.unknown);
    } catch (_) {
      // SocketException, TimeoutException o el ClientException de http: la
      // solicitud no llegó. El mensaje nunca llega al usuario.
      throw const ProfileUpdateException(ProfileUpdateFailure.network);
    }
  }
}
