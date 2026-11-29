import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Categorías predeterminadas con su estilo visual (guía de estilo §5.4.1 y §5.4.3).
///
/// Es un mapeo de presentación: la entidad Categoría del dominio llega en la Fase 4.
/// El color depende del tema: se lee de la [AppPalette] actual.
enum CategoryKind {
  mercado('Mercado', Icons.shopping_cart_outlined),
  transporte('Transporte', Icons.directions_bus_outlined),
  ocio('Ocio', Icons.local_cafe_outlined),
  servicios('Servicios', Icons.lightbulb_outline),
  restaurantes('Restaurantes', Icons.restaurant_outlined),
  otros('Otros', Icons.more_horiz),
  ingreso('Ingreso', Icons.arrow_upward_rounded);

  const CategoryKind(this.label, this.icon);

  /// Nombre visible para el usuario.
  final String label;

  /// Ícono de línea de la categoría.
  final IconData icon;

  /// Color propio de la categoría en la [palette] del tema.
  Color color(AppPalette palette) => switch (this) {
    mercado => palette.categoryMercado,
    transporte => palette.categoryTransporte,
    ocio => palette.categoryOcio,
    servicios => palette.categoryServicios,
    restaurantes => palette.categoryRestaurantes,
    otros => palette.categoryOtros,
    ingreso => palette.categoryIngreso,
  };

  /// Fondo pastel (opaco): el color de la categoría mezclado con la superficie.
  Color backgroundColor(AppPalette palette) =>
      Color.lerp(palette.surface, color(palette), palette.categoryTint)!;
}
