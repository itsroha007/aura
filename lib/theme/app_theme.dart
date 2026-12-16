import 'package:flutter/material.dart';

class AppColors {
  static const purple = Color(0xFF7952B8);
  static const lavender = Color(0xFFE7DDF8);
  static const softPink = Color(0xFFF8C8D4);
  static const peach = Color(0xFFFFE6DC);
  static const darkText = Color(0xFF28243A);
  static const mutedText = Color(0xFF6B6480);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
        scaffoldBackgroundColor: Colors.white,
      );
}