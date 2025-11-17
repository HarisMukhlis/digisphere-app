// lib/utils/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryText = Color(0xFF1D1D1F);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color accent = Color(0xFF6E8EFB); // Dari gradient-bg
  static const Color accentLight = Color(0xFFA777E3); // Dari gradient-bg
  static const Color priceRed = Color(0xFFEF4444);
  static const Color bodyBackground = Color(0xFFF5F5F7);
  static const Color cardBackground = Colors.white;
  static const Color lightGrey = Color(0xFFE5E7EB); // border-gray-200
  static const Color iconGrey = Color(0xFF4B5563); // text-gray-700 untuk ikon
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient creatorGradient = LinearGradient(
    colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}