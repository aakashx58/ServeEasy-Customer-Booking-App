import 'package:flutter/material.dart';

/// Responsive breakpoints and scaling helpers for iPhone SE to iPad Pro.
class ResponsiveUtils {
  const ResponsiveUtils._();

  static const double compactPhoneWidth = 360;
  static const double tabletBreakpoint = 700;
  static const double largeTabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  static double screenWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isCompactPhone(BuildContext context) =>
      screenWidth(context) < compactPhoneWidth;

  static bool isTablet(BuildContext context) =>
      screenWidth(context) >= tabletBreakpoint;

  static bool isTabletWidth(double width) => width >= tabletBreakpoint;

  static double scaleFactor(BuildContext context) {
    final width = screenWidth(context);
    if (width < compactPhoneWidth) return 0.875;
    if (width < 600) return 1.0;
    if (width < largeTabletBreakpoint) return 1.05;
    if (width < desktopBreakpoint) return 1.1;
    return 1.15;
  }

  static double scale(BuildContext context, double baseValue) =>
      baseValue * scaleFactor(context);

  static T value<T>(
    BuildContext context, {
    required T phone,
    required T tablet,
  }) => isTablet(context) ? tablet : phone;
}

extension ResponsiveContext on BuildContext {
  bool get isCompactPhone => ResponsiveUtils.isCompactPhone(this);
  bool get isTablet => ResponsiveUtils.isTablet(this);

  double scaled(double baseValue) => ResponsiveUtils.scale(this, baseValue);

  T responsiveValue<T>({required T phone, required T tablet}) =>
      ResponsiveUtils.value(this, phone: phone, tablet: tablet);
}
