import 'package:flutter/material.dart';

class AppTheme {
  // Ajuste aqui sua cor principal (a do seu botão)
  static const Color brandBlue = Color(0xFF2F6E97);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: brandBlue,
      brightness: Brightness.light,
    );

    final cs = base.colorScheme;

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF3F5F8),
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// Tokens visuais do app (sombras, blur etc.)
class AppUi {
  static List<BoxShadow> softShadow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.10),
          blurRadius: 24,
          spreadRadius: 2,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> logoGlow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.25),
          blurRadius: 42,
          spreadRadius: 8,
          offset: const Offset(0, 14),
        ),
      ];
}
