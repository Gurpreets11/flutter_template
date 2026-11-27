import 'package:flutter/material.dart';

/// Pastel brand palette. Change these values to rebrand a new project.
///
/// Primary is slightly deeper than a pure pastel so white text on gradient
/// buttons stays readable; re-check contrast if you change it.
class AppPalette {
  const AppPalette._();

  static const primary = Color(0xFF6168E8); // soft indigo
  static const secondary = Color(0xFF7ED9A6); // mint
  static const accent = Color(0xFFFFB5A7); // peach
  static const background = Color(0xFFF7F8FF);
  static const surface = Colors.white;
  static const error = Color(0xFFE5576B);
  static const textPrimary = Color(0xFF2B2D42);

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF8E94F5), primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF6168E8), Color(0xFF7BA7F0), Color(0xFF7ED9A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
