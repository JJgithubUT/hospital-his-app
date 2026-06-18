import 'package:flutter/material.dart';

enum AppThemeColor {
  custom,
  blue,
  red,
  yellow,
  pink,
  purple,
  green,
}

class AppTheme {
  final AppThemeColor selectedColor;

  AppTheme({this.selectedColor = AppThemeColor.custom});

  Color _getColor() {
    switch (selectedColor) {
      case AppThemeColor.custom:
        return const Color(0xFF49149F);
      case AppThemeColor.blue:
        return Colors.blue;
      case AppThemeColor.red:
        return Colors.red;
      case AppThemeColor.yellow:
        return Colors.yellow;
      case AppThemeColor.pink:
        return Colors.pink;
      case AppThemeColor.purple:
        return Colors.purple;
      case AppThemeColor.green:
        return Colors.green;
    }
  }

  ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: _getColor(),
    );
  }
}