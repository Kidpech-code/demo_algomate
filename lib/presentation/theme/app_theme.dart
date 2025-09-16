import 'package:flutter/material.dart';

/// Centralized theme and color definitions for AlgoMate demo app.
class AppTheme {
  // Glassmorphism effect
  static BoxDecoration get glassDecoration => BoxDecoration(
    color: Colors.white.withOpacity(0.08),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: glassBorder, width: 1.5),
    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 8))],
    backgroundBlendMode: BlendMode.overlay,
  );

  static const Color glassBorder = Color(0x33FFFFFF);

  // Main color palette
  static const Color primaryColor = Color(0xFF4F8EFF);
  static const Color secondaryColor = Color(0xFF00E6D3);
  static const Color accentColor = Color(0xFFFFB300);
  static const Color successColor = Color(0xFF00C853);
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color warningColor = Color(0xFFFFA000); // Amber darken-2

  // Gradients
  static const Gradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFF0F2027), // deep blue
      Color(0xFF2C5364), // navy
      Color(0xFF1A2980), // blue-purple
      Color(0xFF26D0CE), // cyan
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient primaryGradient = LinearGradient(
    colors: [primaryColor, secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Text styles (example, can be extended)
  static TextStyle get glassTitle => const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2);
}
