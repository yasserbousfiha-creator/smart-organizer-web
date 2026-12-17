import 'package:flutter/material.dart';

/// Light palette of the public landing page (matches smartorganizer.shop/get).
/// The gated screens (portal, prayers…) keep their own dark [AppColors].
class SiteColors {
  SiteColors._();

  static const Color bg = Color(0xFFF5FBFD);
  static const Color surface = Colors.white;
  static const Color soft = Color(0xFFEEF8FB);
  static const Color line = Color(0xFFDCEFF5);
  static const Color lineSoft = Color(0xFFE3F1F5);

  static const Color ink = Color(0xFF0F3A4D);
  static const Color muted = Color(0xFF4B6B78);
  static const Color navText = Color(0xFF3D5F6E);
  static const Color onDarkMuted = Color(0xFFC7E3EC);

  static const Color teal = Color(0xFF0B9EC4);
  static const Color tealDeep = Color(0xFF0A6F93);
  static const Color violet = Color(0xFF6D5DF5);
  static const Color coral = Color(0xFFE8613F);
  static const Color green = Color(0xFF0E9F6E);
  static const Color greenDeep = Color(0xFF0E8A5F);
  static const Color gold = Color(0xFFC08A2E);
  static const Color live = Color(0xFF22C55E);
  static const Color appStoreBlack = Color(0xFF0F172A);

  static const Color blobTeal = Color(0xFF7DD8EE);
  static const Color blobViolet = Color(0xFFB9B0FF);
  static const Color blobPeach = Color(0xFFFFC2AE);
  static const Color mint = Color(0xFF9BE7C4);

  static List<BoxShadow> cardShadow([double a = 0.08]) => [
        BoxShadow(
          color: const Color(0xFF0B6E8C).withValues(alpha: a),
          blurRadius: 34,
          offset: const Offset(0, 14),
        ),
      ];
}
