import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../security/database_key_store.dart';

/// Preferencia de apariencia (Automático, Claro u Oscuro), en el
/// almacenamiento seguro. Es del dispositivo, no de los datos: ningún borrado
/// la quita (ni "Cerrar sesión y borrar los datos de este celular" ni otra
/// cuenta), así el login sale en el modo elegido.
abstract interface class ThemeModeStore {
  /// Modo guardado, o null si el usuario nunca lo confirmó.
  Future<ThemeMode?> read();

  Future<void> write(ThemeMode mode);
}

class SecureThemeModeStore implements ThemeModeStore {
  const SecureThemeModeStore([this._storage = DatabaseKeyStore.defaultStorage]);

  /// Nombre de la entrada en el almacenamiento seguro.
  static const String modeKey = 'mislukas.theme_mode';

  final FlutterSecureStorage _storage;

  @override
  Future<ThemeMode?> read() async {
    final value = await _storage.read(key: modeKey);
    return ThemeMode.values.where((m) => m.name == value).firstOrNull;
  }

  @override
  Future<void> write(ThemeMode mode) =>
      _storage.write(key: modeKey, value: mode.name);
}

final themeModeStoreProvider = Provider<ThemeModeStore>(
  (ref) => const SecureThemeModeStore(),
);

/// Modo guardado, leído en main() antes de runApp: el splash de Flutter y el
/// login salen ya en el modo correcto.
final initialThemeModeProvider = Provider<ThemeMode?>((ref) => null);

@immutable
class ThemeModeState {
  const ThemeModeState({
    required this.mode,
    required this.confirmed,
    this.askedThisSession = false,
  });

  final ThemeMode mode;

  /// El usuario eligió "Siempre" o cambió la apariencia en el Perfil: el modo
  /// está guardado y el botón de Inicio ya no pregunta.
  final bool confirmed;

  /// Respondió "Solo esta sesión": no se pregunta de nuevo hasta reabrir.
  final bool askedThisSession;

  /// El botón de Inicio debe preguntar después de cambiar el modo.
  bool get shouldAsk => !confirmed && !askedThisSession;

  @override
  bool operator ==(Object other) =>
      other is ThemeModeState &&
      other.mode == mode &&
      other.confirmed == confirmed &&
      other.askedThisSession == askedThisSession;

  @override
  int get hashCode => Object.hash(mode, confirmed, askedThisSession);
}

final themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeModeState>(
      ThemeModeController.new,
    );

class ThemeModeController extends Notifier<ThemeModeState> {
  @override
  ThemeModeState build() {
    final saved = ref.read(initialThemeModeProvider);
    return ThemeModeState(
      mode: saved ?? ThemeMode.system,
      confirmed: saved != null,
    );
  }

  /// Botón de Inicio: pasa al modo contrario del que se ve ([current]). Si la
  /// preferencia ya está confirmada, la guarda.
  Future<void> toggle(Brightness current) async {
    final next = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    state = ThemeModeState(
      mode: next,
      confirmed: state.confirmed,
      askedThisSession: state.askedThisSession,
    );
    if (state.confirmed) await _save(next);
  }

  /// "Siempre", o la fila Apariencia del Perfil: guarda [mode].
  Future<void> setAlways(ThemeMode mode) async {
    state = ThemeModeState(
      mode: mode,
      confirmed: true,
      askedThisSession: state.askedThisSession,
    );
    await _save(mode);
  }

  /// "Solo esta sesión": no guarda; se pregunta de nuevo al reabrir la app.
  void keepForSession() {
    state = ThemeModeState(
      mode: state.mode,
      confirmed: state.confirmed,
      askedThisSession: true,
    );
  }

  // Si el almacenamiento falla, el modo vale para esta sesión.
  Future<void> _save(ThemeMode mode) =>
      ref.read(themeModeStoreProvider).write(mode).catchError((Object _) {});
}
