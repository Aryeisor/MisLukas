import 'package:flutter/material.dart';

/// Paleta de colores de MisLukas por brillo (guía de estilo, docs/05-diseno-ui.md
/// §5.4.1 y §5.4.6). Los widgets la leen con `context.palette`; nunca usan
/// colores sueltos. [AppPalette.light] conserva los valores del modo claro de
/// siempre y [AppPalette.dark] es la paleta oscura aprobada.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryLight,
    required this.action,
    required this.onAction,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.selectedSegment,
    required this.border,
    required this.controlBorder,
    required this.disabled,
    required this.onDisabled,
    required this.fieldDisabledBackground,
    required this.fieldDisabledText,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.successLight,
    required this.successBorder,
    required this.successText,
    required this.error,
    required this.errorLight,
    required this.errorBorder,
    required this.errorText,
    required this.warning,
    required this.warningBackground,
    required this.warningBorder,
    required this.warningText,
    required this.infoBackground,
    required this.infoBorder,
    required this.infoText,
    required this.brandFill,
    required this.onBrandFill,
    required this.onBrandFillMuted,
    required this.snackSuccess,
    required this.snackError,
    required this.snackInfo,
    required this.onSnack,
    required this.camera,
    required this.onCamera,
    required this.categoryMercado,
    required this.categoryTransporte,
    required this.categoryOcio,
    required this.categoryServicios,
    required this.categoryRestaurantes,
    required this.categoryOtros,
    required this.categoryIngreso,
    required this.categoryTint,
  });

  /// Modo claro: los mismos valores de la guía 5.4.1.
  static const AppPalette light = AppPalette(
    primary: Color(0xFF2563EB),
    primaryLight: Color(0xFFEFF6FF),
    action: Color(0xFF111827),
    onAction: Color(0xFFFFFFFF),
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    // Gris claro para contenedores secundarios: selector de pestañas,
    // cajas de ícono sin seleccionar e indicador sin conexión.
    surfaceMuted: Color(0xFFF1F5F9),
    selectedSegment: Color(0xFFFFFFFF),
    border: Color(0xFFE5E7EB),
    controlBorder: Color(0xFFE5E7EB),
    disabled: Color(0xFFD1D5DB),
    onDisabled: Color(0xFFFFFFFF),
    // Campo que no se puede editar (correo en Nombre, pantalla 10a).
    fieldDisabledBackground: Color(0xFFF1F5F9),
    fieldDisabledText: Color(0xFF6B7280),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    success: Color(0xFF16A34A),
    successLight: Color(0xFFDCFCE7),
    successBorder: Color(0xFFBBF7D0),
    successText: Color(0xFF16A34A),
    error: Color(0xFFDC2626),
    errorLight: Color(0xFFFEE2E2),
    errorBorder: Color(0xFFFECACA),
    errorText: Color(0xFFDC2626),
    // Ámbar para indicadores gráficos de nivel medio (fortaleza de contraseña).
    warning: Color(0xFFF59E0B),
    warningBackground: Color(0xFFFEF9C3),
    warningBorder: Color(0xFFFDE68A),
    warningText: Color(0xFF854D0E),
    infoBackground: Color(0xFFEFF6FF),
    infoBorder: Color(0xFFBFDBFE),
    infoText: Color(0xFF2563EB),
    brandFill: Color(0xFF2563EB),
    onBrandFill: Color(0xFFFFFFFF),
    onBrandFillMuted: Color(0xFFEFF6FF),
    snackSuccess: Color(0xFF16A34A),
    snackError: Color(0xFFDC2626),
    snackInfo: Color(0xFF111827),
    onSnack: Color(0xFFFFFFFF),
    camera: Color(0xFF111827),
    onCamera: Color(0xFFFFFFFF),
    categoryMercado: Color(0xFF2563EB),
    categoryTransporte: Color(0xFFF59E0B),
    categoryOcio: Color(0xFF8B5CF6),
    categoryServicios: Color(0xFF0D9488),
    // Definido en la Fase 1: la guía 5.4.1 no incluía un color para Restaurantes.
    // Se eligió rosa para diferenciarlo del naranja de Transporte.
    categoryRestaurantes: Color(0xFFDB2777),
    categoryOtros: Color(0xFFF87171),
    categoryIngreso: Color(0xFF16A34A),
    categoryTint: 0.12,
  );

  /// Modo oscuro aprobado (docs/05 §5.4.6).
  static const AppPalette dark = AppPalette(
    primary: Color(0xFF60A5FA),
    primaryLight: Color(0xFF162447),
    action: Color(0xFFF1F5F9),
    onAction: Color(0xFF0B1220),
    background: Color(0xFF0B1220),
    surface: Color(0xFF151E2E),
    surfaceMuted: Color(0xFF1E293B),
    // Más claro que la pista: en oscuro lo elevado se aclara.
    selectedSegment: Color(0xFF334155),
    border: Color(0xFF2B3A52),
    // Ajuste de contraste: el borde de campos y botones con borde debe llegar
    // a 3:1 sobre la superficie (2B3A52 da 1,5:1).
    controlBorder: Color(0xFF64748B),
    disabled: Color(0xFF64748B),
    onDisabled: Color(0xFF0B1220),
    fieldDisabledBackground: Color(0xFF1E293B),
    fieldDisabledText: Color(0xFF94A3B8),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    success: Color(0xFF4ADE80),
    successLight: Color(0xFF0F2A1C),
    successBorder: Color(0xFF166534),
    successText: Color(0xFF86EFAC),
    error: Color(0xFFF87171),
    errorLight: Color(0xFF3B1519),
    errorBorder: Color(0xFF7F1D1D),
    errorText: Color(0xFFFCA5A5),
    warning: Color(0xFFFBBF24),
    warningBackground: Color(0xFF2A2008),
    warningBorder: Color(0xFF854D0E),
    warningText: Color(0xFFFCD34D),
    infoBackground: Color(0xFF162447),
    infoBorder: Color(0xFF1E3A8A),
    infoText: Color(0xFF93C5FD),
    // La tarjeta de saldo conserva el azul de la marca con texto blanco.
    brandFill: Color(0xFF2563EB),
    onBrandFill: Color(0xFFFFFFFF),
    onBrandFillMuted: Color(0xFFEFF6FF),
    // Fondos oscuros para que el texto blanco del aviso llegue a 4,5:1.
    snackSuccess: Color(0xFF166534),
    snackError: Color(0xFFB91C1C),
    snackInfo: Color(0xFF2B3A52),
    onSnack: Color(0xFFFFFFFF),
    camera: Color(0xFF111827),
    onCamera: Color(0xFFFFFFFF),
    categoryMercado: Color(0xFF60A5FA),
    categoryTransporte: Color(0xFFFBBF24),
    categoryOcio: Color(0xFFA78BFA),
    categoryServicios: Color(0xFF2DD4BF),
    categoryRestaurantes: Color(0xFFF472B6),
    categoryOtros: Color(0xFFF87171),
    categoryIngreso: Color(0xFF4ADE80),
    categoryTint: 0.18,
  );

  // Marca y acción
  final Color primary;
  final Color primaryLight;
  final Color action;
  final Color onAction;

  // Superficies
  final Color background;
  final Color surface;
  final Color surfaceMuted;

  /// Opción activa de AppSegmentedTabs sobre [surfaceMuted].
  final Color selectedSegment;
  final Color border;

  /// Borde de controles interactivos (campos, botones con borde, chips).
  final Color controlBorder;
  final Color disabled;
  final Color onDisabled;
  final Color fieldDisabledBackground;
  final Color fieldDisabledText;

  // Texto
  final Color textPrimary;
  final Color textSecondary;

  // Estados: color de indicador, fondo, borde y texto sobre ese fondo.
  final Color success;
  final Color successLight;
  final Color successBorder;
  final Color successText;
  final Color error;
  final Color errorLight;
  final Color errorBorder;
  final Color errorText;
  final Color warning;
  final Color warningBackground;
  final Color warningBorder;
  final Color warningText;
  final Color infoBackground;
  final Color infoBorder;
  final Color infoText;

  /// Relleno azul de la marca (tarjeta de saldo, "Área detectada"), igual en
  /// los dos modos, con su texto.
  final Color brandFill;
  final Color onBrandFill;
  final Color onBrandFillMuted;

  // Fondos de AppSnackbar y su texto.
  final Color snackSuccess;
  final Color snackError;
  final Color snackInfo;
  final Color onSnack;

  /// Visor de la cámara y vista previa del recibo: siempre oscuros.
  final Color camera;
  final Color onCamera;

  // Categorías
  final Color categoryMercado;
  final Color categoryTransporte;
  final Color categoryOcio;
  final Color categoryServicios;
  final Color categoryRestaurantes;
  final Color categoryOtros;
  final Color categoryIngreso;

  /// Proporción del color de la categoría mezclado con [surface] para su
  /// fondo pastel.
  final double categoryTint;

  @override
  AppPalette copyWith() => this;

  // Los temas cambian sin animar colores intermedios.
  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppPaletteContext on BuildContext {
  /// Paleta del tema actual.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
