import 'package:flutter/material.dart';

/// Base contract holding the semantic color fields for light and dark themes.
abstract class BaseColors {
  late final Color primary;
  late final Color onPrimary;
  late final Color secondary;
  late final Color onSecondary;
  late final Color surface;
  late final Color onSurface;
  late final Color onSurfaceVariant;
  late final Color surfaceContainerHighest;
  late final Color outlineVariant;
  late final Color error;
  late final Color primaryContainer;
  late final Color warning;
  late final Color success;
}
