import 'package:flutter/material.dart';
import 'package:mislukas/core/theme/theme_mode_controller.dart';

/// Apariencia guardada en memoria, para las pruebas.
class MemoryThemeModeStore implements ThemeModeStore {
  ThemeMode? saved;

  @override
  Future<ThemeMode?> read() async => saved;

  @override
  Future<void> write(ThemeMode mode) async => saved = mode;
}
