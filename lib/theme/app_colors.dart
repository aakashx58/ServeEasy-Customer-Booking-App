import 'package:flutter/material.dart';
import 'base_colors.dart';

class AppColors extends BaseColors {
  AppColors.light() : super() {
    primary = const Color(0xFF1557F6); // Royal Blue
    onPrimary = Colors.white;
    secondary = const Color(0xFF12B8F5); // Sky Cyan
    onSecondary = Colors.white;
    surface = Colors.white;
    onSurface = const Color(0xFF111827);
    onSurfaceVariant = const Color(0xFF5B6476);
    surfaceContainerHighest = const Color(0xFFF2F5FA);
    outlineVariant = const Color(0xFFD0D7E6);
    error = const Color(0xFFD63031);
    primaryContainer = const Color(0xFFE6EDFF);
    warning = const Color(0xFFE17055);
    success = const Color(0xFF00B894);
  }

  AppColors.dark() : super() {
    primary = const Color(0xFF5A8BFF); // Royal Blue (Dark)
    onPrimary = const Color(0xFF06153D);
    secondary = const Color(0xFF3FD0FF); // Sky Cyan (Dark)
    onSecondary = const Color(0xFF042736);
    surface = const Color(0xFF0F131D);
    onSurface = const Color(0xFFF1F5FD);
    onSurfaceVariant = const Color(0xFFAAB4CA);
    surfaceContainerHighest = const Color(0xFF1B2233);
    outlineVariant = const Color(0xFF333E57);
    error = const Color(0xFFFF7675);
    primaryContainer = const Color(0xFF13275C);
    warning = const Color(0xFFFFB199);
    success = const Color(0xFF2EE6C0);
  }

  factory AppColors.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark
        ? AppColors.dark()
        : AppColors.light();
  }

  static AppColors of(BuildContext context) {
    return AppColors.fromBrightness(Theme.of(context).brightness);
  }
}
