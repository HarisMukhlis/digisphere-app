// lib/utils/app_text_styles.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/utils/app_colors.dart'; // Ganti path impor

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryText,
    fontFamily: 'Inter', // Pastikan font Inter ada di pubspec.yaml
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryText,
    fontFamily: 'Inter',
  );

  static const TextStyle bodyText = TextStyle(
    fontSize: 14,
    color: AppColors.primaryText,
    fontFamily: 'Inter',
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.secondaryText,
    fontFamily: 'Inter',
  );
  
  static const TextStyle buttonText = TextStyle(
    fontSize: 14, // Ukuran default untuk teks tombol
    fontWeight: FontWeight.w600, // Sedikit lebih tebal
    fontFamily: 'Inter',
  );
}
