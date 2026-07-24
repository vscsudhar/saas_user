import 'package:flutter/material.dart';

class ThemeService extends ChangeNotifier {
  Color _primaryColor = const Color(0xFF9600FF); // Default theme color

  Color get primaryColor => _primaryColor;

  ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      primaryColor: _primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        primary: _primaryColor,
        brightness: Brightness.dark,
        background: const Color(0xFF131416),
        surface: const Color(0xFF1E2024),
      ),
      scaffoldBackgroundColor: const Color(0xFF131416),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E2024),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF2C2F36), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E2024),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2C2F36)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2C2F36)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _primaryColor, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Color(0xFF1E2024),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF131416),
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  void updateThemeColor(String hexColor) {
    try {
      if (hexColor.isEmpty) return;
      if (hexColor.startsWith('#')) {
        hexColor = hexColor.substring(1);
      }
      if (hexColor.length == 6) {
        hexColor = 'FF$hexColor';
      }
      final colorVal = int.parse(hexColor, radix: 16);
      _primaryColor = Color(colorVal);
      notifyListeners();
    } catch (e) {
      // Keep previous color on parse error
    }
  }
}
