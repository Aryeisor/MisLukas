import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/theme/theme_mode_controller.dart';

import '../../helpers/memory_theme_mode_store.dart';

void main() {
  late MemoryThemeModeStore store;

  ProviderContainer create({ThemeMode? initial}) {
    final container = ProviderContainer(
      overrides: [
        themeModeStoreProvider.overrideWithValue(store),
        initialThemeModeProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() => store = MemoryThemeModeStore());

  test('por defecto sigue al sistema, sin confirmar y pregunta', () {
    final state = create().read(themeModeControllerProvider);
    expect(state.mode, ThemeMode.system);
    expect(state.confirmed, isFalse);
    expect(state.shouldAsk, isTrue);
  });

  test('con un modo guardado arranca confirmado y no pregunta', () {
    final state = create(initial: ThemeMode.dark)
        .read(themeModeControllerProvider);
    expect(state.mode, ThemeMode.dark);
    expect(state.shouldAsk, isFalse);
  });

  test('"Siempre" guarda el modo', () async {
    final container = create();
    final controller = container.read(themeModeControllerProvider.notifier);
    await controller.toggle(Brightness.light);
    expect(store.saved, isNull);
    await controller.setAlways(ThemeMode.dark);
    expect(store.saved, ThemeMode.dark);
    expect(container.read(themeModeControllerProvider).confirmed, isTrue);
  });

  test(
    '"Solo esta sesión" no guarda y no vuelve a preguntar hasta reabrir',
    () async {
      final container = create();
      final controller = container.read(themeModeControllerProvider.notifier);
      await controller.toggle(Brightness.light);
      controller.keepForSession();
      await controller.toggle(Brightness.dark);
      final state = container.read(themeModeControllerProvider);
      expect(state.mode, ThemeMode.light);
      expect(state.shouldAsk, isFalse);
      expect(store.saved, isNull);
      // Al reabrir (sin modo guardado) vuelve a preguntar.
      expect(create().read(themeModeControllerProvider).shouldAsk, isTrue);
    },
  );

  test('confirmado, el botón alterna y guarda sin preguntar', () async {
    final container = create(initial: ThemeMode.light);
    await container
        .read(themeModeControllerProvider.notifier)
        .toggle(Brightness.light);
    expect(store.saved, ThemeMode.dark);
    expect(container.read(themeModeControllerProvider).shouldAsk, isFalse);
  });

  test('el almacenamiento seguro guarda y lee el modo', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const secure = SecureThemeModeStore(FlutterSecureStorage());
    expect(await secure.read(), isNull);
    await secure.write(ThemeMode.system);
    expect(await secure.read(), ThemeMode.system);
  });
}
