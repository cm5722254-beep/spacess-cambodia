import 'package:flutter/material.dart';

/// Next-generation bright, clean, light-first design system for Spaces Cambodia.
/// All colors are tuned for maximum readability (Khmer & English) and fast 60fps rendering.
class AppTheme {
  static bool get isDark => false;

  // Brand & Semantic Accents
  static Color get accentBlue => const Color(0xFF2563EB);
  static Color get accentCyan => const Color(0xFF0EA5E9);
  static Color get accentIndigo => const Color(0xFF4F46E5);
  static Color get accentPurple => const Color(0xFF7C3AED);
  static Color get accentCrimson => const Color(0xFFF43F5E);
  static Color get accentGreen => const Color(0xFF10B981);
  static Color get accentAmber => const Color(0xFFF59E0B);

  // Gradients
  static LinearGradient get brandGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
      );

  static LinearGradient get storyGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFF43F5E)],
      );

  // Clean Light Surfaces
  static Color get scaffoldBg => const Color(0xFFF4F6FB);
  static Color get surfaceBg => const Color(0xFFFFFFFF);
  static Color get cardBg => const Color(0xFFFFFFFF);
  static Color get modalBg => const Color(0xFFFAFBFD);
  static Color get fieldBg => const Color(0xFFEEF2F8);
  static Color get navBarBg => const Color(0xFAFFFFFF);

  // Typography Colors (High Contrast)
  static Color get primaryText => const Color(0xFF0F172A);
  static Color get secondaryText => const Color(0xFF475569);
  static Color get tertiaryText => const Color(0xFF64748B);

  // Borders & Hairlines
  static Color get border => const Color(0xFFE2E8F0);
  static Color get cardBorder => const Color(0xFFE6ECF5);
  static Color get divider => const Color(0xFFE5EAF2);

  // Modern Frosted Tokens (Zero heavy GPU blur)
  static Color get glassBg => const Color(0xF7FFFFFF);
  static Color get glassElevatedBg => const Color(0xFFFFFFFF);
  static Color get glassPillBg => const Color(0xFFF1F5FB);
  static Color get glassActivePillBg => const Color(0x1F2563EB);
  static Color get glassSpecularTop => const Color(0xFFE2E8F0);
  static Color get glassSpecularBottom => const Color(0xFFCBD5E1);
  static Color get glassShadow => const Color(0x0E0F172A);

  static List<Color> get ambientBgColors => const [
        Color(0xFFF6F8FC),
        Color(0xFFF1F5FC),
        Color(0xFFF7F9FD),
      ];
}
