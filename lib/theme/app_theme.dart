import 'package:flutter/material.dart';

/// Design tokens extracted from the Figma file "MT_Brew Joy (Copy)".
/// Centralised so every screen reads the same palette/typography.
class AppTheme {
  AppTheme._();

  // Fonts (register the .ttf files in pubspec.yaml to activate).
  static const String font = 'BeVietnamPro';
  static const String jakarta = 'PlusJakartaSans';

  // Core palette
  static const Color white = Color(0xFFFEFEFE);
  static const Color dark = Color(0xFF1D1B20); // headings / strong text
  static const Color muted = Color(0xFF66666E); // secondary text + inactive icons
  static const Color primary = Color(0xFFFB4F15); // brand orange
  static const Color searchBg = Color(0xFFFCFBFB);
  static const Color searchBorder = Color(0xFFE4BEB4); // used at 0.3 alpha
  static const Color searchHint = Color(0xFF907067);
  static const Color bannerBg = Color(0xFFFB4F15); // used at 0.05 alpha
  static const Color bannerBorder = Color(0xFFFF5722); // used at 0.2 alpha, dashed
  static const Color emptySub = Color(0xFFA9A9A9);
  static const Color navBar = Color(0xFFFDFDFD);
  static const Color blurTint = Color(0xFFFFDBD1); // hero glow, 0.2 alpha
  static const Color cardBorder = Color(0xFFE4BEB4); // used at 0.1 alpha
  static const Color dateText = Color(0xFF717171);

  // Recipes tab
  static const Color chipText = Color(0xFF5B4039);

  // Journal tab
  static const Color journalText = Color(0xFF2D3436);
  static const Color journalSub = Color(0xFF636E72);
  static const Color journalBorder = Color(0xFFF9FAFB);
  static const Color pillPeach = Color(0xFFFEF2F2);
  static const Color pillAmber = Color(0xFFFFF7ED);
  static const Color badgeOn = Color(0xFFEA580C);
  static const Color pillOn = Color(0xFFFB4F15); // used at 0.1 alpha
}
