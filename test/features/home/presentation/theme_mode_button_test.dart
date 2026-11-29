import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/theme/app_theme.dart';
import 'package:mislukas/core/theme/theme_mode_controller.dart';
import 'package:mislukas/features/home/presentation/theme_mode_button.dart';

import '../../../helpers/memory_theme_mode_store.dart';

void main() {
  late MemoryThemeModeStore store;

  Future<void> pumpButton(WidgetTester tester, {ThemeMode? initial}) {
    store = MemoryThemeModeStore();
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeStoreProvider.overrideWithValue(store),
          initialThemeModeProvider.overrideWithValue(initial),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ref.watch(themeModeControllerProvider).mode,
            home: const Scaffold(body: Center(child: ThemeModeButton())),
          ),
        ),
      ),
    );
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(ThemeModeButton))).brightness;

  testWidgets('la primera vez cambia el modo y pregunta; "Siempre" guarda', (
    tester,
  ) async {
    await pumpButton(tester);
    await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
    await tester.pumpAndSettle();

    expect(brightness(tester), Brightness.dark);
    expect(
      find.text(
        '¿Usar el modo oscuro solo en esta sesión o como predeterminado?',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Siempre'));
    await tester.pumpAndSettle();

    expect(store.saved, ThemeMode.dark);
    expect(find.byTooltip('Cambiar a modo claro'), findsOneWidget);
  });

  testWidgets('"Solo esta sesión" no guarda y no vuelve a preguntar', (
    tester,
  ) async {
    await pumpButton(tester);
    await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Solo esta sesión'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cambiar a modo claro'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);
    expect(find.byType(AlertDialog), findsNothing);
    expect(store.saved, isNull);
  });

  testWidgets('con la preferencia guardada solo alterna y guarda', (
    tester,
  ) async {
    await pumpButton(tester, initial: ThemeMode.dark);
    await tester.tap(find.byTooltip('Cambiar a modo claro'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(brightness(tester), Brightness.light);
    expect(store.saved, ThemeMode.light);
  });

  testWidgets('el botón mide al menos 48 dp', (tester) async {
    await pumpButton(tester);
    final size = tester.getSize(find.byType(ThemeModeButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });
}
