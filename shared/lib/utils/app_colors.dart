import 'package:flutter/material.dart';

/// Brand, semantic, and neutral palette for guru and trainer apps.
abstract final class AppColors {
  // Brand
  static const Color guruPrimary = Color(0xFF1769E0);
  static const Color trainerPrimary = Color(0xFFE50914);

  // Semantic
  static const Color success = Color(0xFF12B76A);
  static const Color warning = Color(0xFFF79009);
  static const Color error = Color(0xFFD92D20);

  // Grey scale
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF2F4F7);
  static const Color grey200 = Color(0xFFE4E7EC);
  static const Color grey300 = Color(0xFFD0D5DD);
  static const Color grey400 = Color(0xFF98A2B3);
  static const Color grey500 = Color(0xFF667085);
  static const Color grey600 = Color(0xFF475467);
  static const Color grey700 = Color(0xFF344054);
  static const Color grey800 = Color(0xFF1D2939);
  static const Color grey900 = Color(0xFF101828);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  /// Surface tints derived from a brand [primary].
  static Color primaryContainer(Color primary) =>
      Color.alphaBlend(primary.withValues(alpha: 0.12), white);

  static Color onPrimaryContainer(Color primary) =>
      Color.alphaBlend(primary.withValues(alpha: 0.88), grey900);
}
