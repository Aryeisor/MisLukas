import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Tema visual de MisLukas (guía de estilo, docs/05-diseno-ui.md §5.4). Claro
/// y oscuro comparten los mismos componentes; solo cambia la [AppPalette].
abstract final class AppTheme {
  static const String _fontFamily = 'DMSans';

  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  /// Íconos de las barras de estado y de navegación del sistema según el tema.
  static SystemUiOverlayStyle overlayStyle(AppPalette p, Brightness b) {
    final icons = b == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      // iOS usa el brillo del fondo, no el de los íconos.
      statusBarBrightness: b,
      systemNavigationBarColor: p.surface,
      systemNavigationBarDividerColor: p.border,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
      primary: p.primary,
      surface: p.surface,
      error: p.error,
    );
    // En oscuro, los roles del esquema que usan diálogos, menús, calendario y
    // casillas salen de la paleta aprobada. El claro queda como siempre.
    final scheme = isDark
        ? colorScheme.copyWith(
            onPrimary: p.onAction,
            onSurface: p.textPrimary,
            onSurfaceVariant: p.textSecondary,
            outline: p.controlBorder,
            outlineVariant: p.border,
            surfaceContainerLowest: p.background,
            surfaceContainerLow: p.surface,
            surfaceContainer: p.surface,
            surfaceContainerHigh: p.surface,
            surfaceContainerHighest: p.surfaceMuted,
            inverseSurface: p.textPrimary,
            onInverseSurface: p.background,
          )
        : colorScheme;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final textTheme = _textTheme(p);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: _fontFamily,
      colorScheme: scheme,
      extensions: [p],
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.action,
          foregroundColor: p.onAction,
          disabledBackgroundColor: p.disabled,
          disabledForegroundColor: p.onDisabled,
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.surface,
          foregroundColor: p.textPrimary,
          disabledBackgroundColor: p.surface,
          disabledForegroundColor: p.textSecondary,
          side: BorderSide(color: p.controlBorder),
          // Ancho completo, como en los bocetos. Dentro de un Row necesita Expanded.
          minimumSize: const Size.fromHeight(AppSpacing.minTouchTarget),
          shape: shape,
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? p.fieldDisabledBackground
              : p.surface,
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        hintStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: p.textSecondary,
        ),
        border: _inputBorder(p.controlBorder),
        enabledBorder: _inputBorder(p.controlBorder),
        // Sin borde de control: el campo bloqueado se ve hundido en los dos modos.
        disabledBorder: _inputBorder(p.border),
        focusedBorder: _inputBorder(
          p.primary,
          width: AppSizes.borderWidthSelected,
        ),
        errorBorder: _inputBorder(p.error),
        focusedErrorBorder: _inputBorder(
          p.error,
          width: AppSizes.borderWidthSelected,
        ),
        errorStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          color: p.error,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        thickness: AppSizes.borderWidth,
        space: AppSpacing.xl,
      ),
      // Barra inferior del color de las tarjetas, sin indicador; la pestaña
      // activa en azul.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.iconLg,
            color: states.contains(WidgetState.selected)
                ? p.primary
                : p.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.primary
                : p.textSecondary,
          ),
        ),
      ),
      // Pista activa azul e inactiva gris, como el horizonte del simulador.
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.border,
        thumbColor: p.primary,
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: shape,
        contentTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.onSnack,
        ),
      ),
    );
  }

  static TextTheme _textTheme(AppPalette p) => TextTheme(
    // Montos principales
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: p.textPrimary,
    ),
    // Títulos de pantalla
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: p.textPrimary,
    ),
    // Títulos de sección
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: p.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: p.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: p.textPrimary,
    ),
    // Fechas, categorías y notas
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: p.textSecondary,
    ),
    // Etiquetas de campo en mayúsculas
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
      color: p.textSecondary,
    ),
  );

  static OutlineInputBorder _inputBorder(
    Color color, {
    double width = AppSizes.borderWidth,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
