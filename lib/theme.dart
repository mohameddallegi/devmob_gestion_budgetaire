import 'package:flutter/material.dart';

/// Colors taken from the Figma mockup (navy header, blue buttons, light-blue cards).
class AppColors {
  static const navy = Color(0xFF17407A);
  static const primary = Color(0xFF2563C8);
  static const lightBlue = Color(0xFFE6F0FF);
  static const card = Color(0xFFF5F7FC);
  static const inputFill = Color(0xFFF2F6FC);
  static const border = Color(0xFFE1E8F4);
  static const textDark = Color(0xFF1B2F5B);
  static const textMuted = Color(0xFF7A8AA3);
  static const dangerBg = Color(0xFFFBEAEA);
  static const danger = Color(0xFFD64545);
  static const expense = Color(0xFFD64545);
  static const income = Color(0xFF1E9E5A);
  static const warning = Color(0xFFE08A1E);

  static const chartPalette = <Color>[
    Color(0xFF2563C8),
    Color(0xFF5B9BF0),
    Color(0xFF17407A),
    Color(0xFFE08A1E),
    Color(0xFF1E9E5A),
    Color(0xFF8E6BD8),
    Color(0xFFD64545),
    Color(0xFF3FB8C9),
  ];

  static Color chartColor(int index) => chartPalette[index % chartPalette.length];
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
    ),
    scaffoldBackgroundColor: Colors.white,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

/// Shared look for every text field (matches the Figma inputs).
InputDecoration inputDecoration(String label, {Widget? suffixIcon, String? hint}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: AppColors.inputFill,
    labelStyle: const TextStyle(color: AppColors.textMuted),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.primary),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}
