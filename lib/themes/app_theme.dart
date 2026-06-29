import 'package:flutter/material.dart';

// 1. Potenciamos el Enum con propiedades integradas
enum AppThemeColor {
  custom(Color(0xFF49149F)),
  blue(Colors.blue),
  red(Colors.red),
  yellow(Colors.yellow),
  pink(Colors.pink),
  purple(Colors.purple),
  green(Colors.green);

  // Guardamos el color directamente en cada valor del enum
  final Color seedColor;
  const AppThemeColor(this.seedColor);
}

class AppTheme {
  final AppThemeColor selectedColor;
  final bool isDarkMode; // Añadimos control de modo oscuro

  const AppTheme({
    this.selectedColor = AppThemeColor.custom,
    this.isDarkMode = false,
  });

  // Método para generar el ThemeData dinámicamente
  ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      brightness: isDarkMode ? Brightness.dark : Brightness.light,
      colorSchemeSeed: selectedColor.seedColor,
      // Aquí puedes personalizar componentes globales si lo deseas en el futuro:
      appBarTheme: const AppBarTheme(
        centerTitle: true,
      ),
    );
  }

  // 3. Método copyWith para facilitar el manejo de estados
  AppTheme copyWith({
    AppThemeColor? selectedColor,
    bool? isDarkMode,
  }) {
    return AppTheme(
      selectedColor: selectedColor ?? this.selectedColor,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}