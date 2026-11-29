import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/theme/app_colors.dart';
import 'package:mislukas/core/theme/category_style.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const p = AppPalette.dark;

  // Texto: 4,5:1 (WCAG 1.4.3).
  final textPairs = <String, (Color, Color)>{
    'textPrimary / background': (p.textPrimary, p.background),
    'textPrimary / surface': (p.textPrimary, p.surface),
    'textSecondary / surface': (p.textSecondary, p.surface),
    'textSecondary / surfaceMuted': (p.textSecondary, p.surfaceMuted),
    'fieldDisabledText / fieldDisabledBackground': (
      p.fieldDisabledText,
      p.fieldDisabledBackground,
    ),
    'primary / surface': (p.primary, p.surface),
    'primary / primaryLight': (p.primary, p.primaryLight),
    'onAction / action': (p.onAction, p.action),
    'onBrandFill / brandFill': (p.onBrandFill, p.brandFill),
    'onBrandFillMuted / brandFill': (p.onBrandFillMuted, p.brandFill),
    'successText / successLight': (p.successText, p.successLight),
    'errorText / errorLight': (p.errorText, p.errorLight),
    'warningText / warningBackground': (p.warningText, p.warningBackground),
    'infoText / infoBackground': (p.infoText, p.infoBackground),
    'error / surface': (p.error, p.surface),
    'success / surface': (p.success, p.surface),
    'onSnack / snackSuccess': (p.onSnack, p.snackSuccess),
    'onSnack / snackError': (p.onSnack, p.snackError),
    'onSnack / snackInfo': (p.onSnack, p.snackInfo),
    'textPrimary / selectedSegment': (p.textPrimary, p.selectedSegment),
  };

  for (final MapEntry(key: name, value: (fg, bg)) in textPairs.entries) {
    test('oscuro, texto $name llega a 4,5:1', () {
      expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
    });
  }

  test('oscuro, bordes de controles e indicadores llegan a 3:1', () {
    expect(contrast(p.controlBorder, p.surface), greaterThanOrEqualTo(3));
    expect(contrast(p.controlBorder, p.background), greaterThanOrEqualTo(3));
    expect(contrast(p.disabled, p.surface), greaterThanOrEqualTo(3));
    expect(contrast(p.warning, p.surface), greaterThanOrEqualTo(3));
  });

  test('oscuro, cada categoría llega a 4,5:1 sobre su fondo pastel', () {
    for (final kind in CategoryKind.values) {
      expect(
        contrast(kind.color(p), kind.backgroundColor(p)),
        greaterThanOrEqualTo(4.5),
        reason: kind.label,
      );
    }
  });

  test('el fondo pastel oscuro se mezcla con la superficie al 18%', () {
    expect(
      CategoryKind.mercado.backgroundColor(p),
      Color.lerp(p.surface, p.categoryMercado, 0.18),
    );
  });

  test('la paleta clara conserva los colores de la guía 5.4.1', () {
    const l = AppPalette.light;
    expect(l.primary, const Color(0xFF2563EB));
    expect(l.action, const Color(0xFF111827));
    expect(l.background, const Color(0xFFF8FAFC));
    expect(l.surface, const Color(0xFFFFFFFF));
    expect(l.border, const Color(0xFFE5E7EB));
    expect(l.controlBorder, l.border);
    expect(l.textSecondary, const Color(0xFF6B7280));
    expect(l.categoryRestaurantes, const Color(0xFFDB2777));
    expect(
      CategoryKind.ocio.backgroundColor(l),
      Color.lerp(l.surface, l.categoryOcio, 0.12),
    );
  });
}
