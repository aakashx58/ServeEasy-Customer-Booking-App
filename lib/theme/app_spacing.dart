import 'package:flutter/material.dart';
import '../core/utils/responsive_utils.dart';

class AppSpacing {
  AppSpacing._();

  static const double _baseUnit = 8.0;

  static const double xs = _baseUnit * 0.5; // 4
  static const double sm = _baseUnit * 0.75; // 6
  static const double md = _baseUnit; // 8
  static const double lg = _baseUnit * 1.5; // 12
  static const double xl = _baseUnit * 2; // 16
  static const double xxl = _baseUnit * 3; // 24
  static const double xxxl = _baseUnit * 4; // 32

  static double responsive(BuildContext context, double baseSpacing) =>
      ResponsiveUtils.scale(context, baseSpacing);

  static EdgeInsets paddingAll(BuildContext context, double base) =>
      EdgeInsets.all(responsive(context, base));

  static EdgeInsets paddingSymmetric(
    BuildContext context, {
    double horizontal = 0,
    double vertical = 0,
  }) => EdgeInsets.symmetric(
    horizontal: responsive(context, horizontal),
    vertical: responsive(context, vertical),
  );

  static EdgeInsets paddingOnly(
    BuildContext context, {
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => EdgeInsets.only(
    left: responsive(context, left),
    top: responsive(context, top),
    right: responsive(context, right),
    bottom: responsive(context, bottom),
  );

  static EdgeInsets marginOnly(
    BuildContext context, {
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => EdgeInsets.only(
    left: responsive(context, left),
    top: responsive(context, top),
    right: responsive(context, right),
    bottom: responsive(context, bottom),
  );

  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusFull = 9999;
}

extension SpacingContext on BuildContext {
  double get spacingXs => AppSpacing.responsive(this, AppSpacing.xs);
  double get spacingSm => AppSpacing.responsive(this, AppSpacing.sm);
  double get spacingMd => AppSpacing.responsive(this, AppSpacing.md);
  double get spacingLg => AppSpacing.responsive(this, AppSpacing.lg);
  double get spacingXl => AppSpacing.responsive(this, AppSpacing.xl);
  double get spacingXxl => AppSpacing.responsive(this, AppSpacing.xxl);
  double get spacingXxxl => AppSpacing.responsive(this, AppSpacing.xxxl);

  EdgeInsets paddingAll(double base) => AppSpacing.paddingAll(this, base);
  EdgeInsets paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      AppSpacing.paddingSymmetric(
        this,
        horizontal: horizontal,
        vertical: vertical,
      );
  EdgeInsets paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => AppSpacing.paddingOnly(
    this,
    left: left,
    top: top,
    right: right,
    bottom: bottom,
  );

  EdgeInsets marginOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => AppSpacing.marginOnly(
    this,
    left: left,
    top: top,
    right: right,
    bottom: bottom,
  );
}
