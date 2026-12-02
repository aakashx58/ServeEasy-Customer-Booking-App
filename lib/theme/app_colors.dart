import 'package:flutter/material.dart';
import 'base_colors.dart';

class AppColors extends BaseColors {
  AppColors.light() : super() {
    primary = const Color(0xFF6C5CE7);
    onPrimary = Colors.white;
    secondary = const Color(0xFF00B894);
    onSecondary = Colors.white;
    surface = Colors.white;
    onSurface = const Color(0xFF1A1A2E);
    onSurfaceVariant = const Color(0xFF63637A);
    surfaceContainerHighest = const Color(0xFFF1F1F8);
    outlineVariant = const Color(0xFFC4C4D4);
    error = const Color(0xFFD63031);
    primaryContainer = const Color(0xFFEDEBFF);
    warning = const Color(0xFFE17055);
    success = const Color(0xFF00B894);
  }

  AppColors.dark() : super() {
    primary = const Color(0xFF9B8CFF);
    onPrimary = const Color(0xFF130E3A);
    secondary = const Color(0xFF2EE6C0);
    onSecondary = const Color(0xFF062920);
    surface = const Color(0xFF12131C);
    onSurface = const Color(0xFFF2F3FA);
    onSurfaceVariant = const Color(0xFFB3B6CC);
    surfaceContainerHighest = const Color(0xFF1F2233);
    outlineVariant = const Color(0xFF393E58);
    error = const Color(0xFFFF7675);
    primaryContainer = const Color(0xFF2D2663);
    warning = const Color(0xFFFFB199);
    success = const Color(0xFF2EE6C0);
  }

  factory AppColors.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? AppColors.dark() : AppColors.light();
  }

  static AppColors of(BuildContext context) {
    return AppColors.fromBrightness(Theme.of(context).brightness);
  }
}
