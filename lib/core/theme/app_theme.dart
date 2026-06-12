import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// -------------------------------------------------------------
// COLORES: Aquí guardamos todos los colores que usa la app
// -------------------------------------------------------------
class AppColors {
  AppColors._(); // Evita que se cree una copia de esta clase

  // Colores para el fondo de las pantallas y tarjetas
  static const bg = Color(0xFF141414);
  static const surface = Color(0xFF1E1E1E);
  static const surface2 = Color(0xFF252525);
  static const surface3 = Color(0xFF2E2E2E);

  // Colores llamativos para botones o detalles
  static const pink = Color(0xFFF0A090);
  static const pinkDark = Color(0xFFC06050);
  static const yellow = Color(0xFFE8E030);
  static const green = Color(0xFF50D870);
  static const greenDark = Color(0xFF28A050);
  static const red = Color(0xFFF04060);
  static const blue = Color(0xFF60B8F8);

  // Colores para textos y bordes
  static const white = Color(0xFFF5F5F0);
  static const muted = Color(0xFF888880);
  static const border = Color(0xFF333330);

  // Colores para estados (alertas, éxito, etc.)
  static const critical = red;
  static const stable = green;
  static const attention = yellow;
}

// -------------------------------------------------------------
// TEXTOS: Estilos de letra configurados con Google Fonts
// -------------------------------------------------------------
class AppTextStyles {
  AppTextStyles._();

  // Tipo de letra estilo "código" (Space Mono)
  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.white,
  }) =>
      GoogleFonts.spaceMono(fontSize: size, fontWeight: weight, color: color);

  // Tipo de letra para el diseño normal (Syne)
  static TextStyle ui({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.white,
  }) =>
      GoogleFonts.syne(fontSize: size, fontWeight: weight, color: color);

  // Estilos ya listos para usar en textos específicos
  static final monoLabel = mono(size: 9, color: AppColors.muted);
  static final monoValue = mono(size: 20, weight: FontWeight.w700);
  static final uiTitle = ui(size: 16, weight: FontWeight.w700);
  static final uiBody = ui(size: 12);
  static final uiCaption = ui(size: 10, color: AppColors.muted);
}

// -------------------------------------------------------------
// TEMA: Configuración visual del modo oscuro de la app
// -------------------------------------------------------------
class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg, // Color de fondo de la app
        
        // Paleta de colores general
        colorScheme: const ColorScheme.dark(
          surface: AppColors.surface,
          primary: AppColors.pink,
          secondary: AppColors.green,
          error: AppColors.red,
          onSurface: AppColors.white,
        ),
        
        // Configuración de las letras para toda la app
        textTheme: GoogleFonts.syneTextTheme(ThemeData.dark().textTheme)
            .apply(bodyColor: AppColors.white, displayColor: AppColors.white),
        
        dividerColor: AppColors.border,
        cardColor: AppColors.surface2,
        
        // Diseño de las tarjetas (Cards)
        cardTheme: const CardThemeData(
          color: AppColors.surface2,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
        
        // Diseño de la barra de navegación de abajo
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.pink,
          unselectedItemColor: AppColors.muted,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        
        // Diseño de la barra superior (AppBar)
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: AppTextStyles.ui(size: 16, weight: FontWeight.w700),
          iconTheme: const IconThemeData(color: AppColors.white),
        ),
        
        // Diseño de los cuadros de texto para escribir (Inputs)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface2,
          
          // Borde normal
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          // Borde cuando no se está usando
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          // Borde cuando el usuario hace clic para escribir
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.pink),
          ),
        ),
      );
}