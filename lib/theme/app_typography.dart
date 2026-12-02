import 'package:flutter/material.dart';

class AppTypography {
  static TextStyle pageTitle(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700) ??
      const TextStyle(fontSize: 28, fontWeight: FontWeight.w700);

  static TextStyle sectionTitle(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700) ??
      const TextStyle(fontSize: 22, fontWeight: FontWeight.w700);

  static TextStyle cardTitle(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600) ??
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

  static TextStyle cardSubtitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith() ??
      const TextStyle(fontSize: 14);

  static TextStyle buttonText(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600) ??
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  static TextStyle caption(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.copyWith() ??
      const TextStyle(fontSize: 12);

  static TextStyle price(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700) ??
      const TextStyle(fontSize: 28, fontWeight: FontWeight.w700);

  static TextStyle priceSmall(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700) ??
      const TextStyle(fontSize: 22, fontWeight: FontWeight.w700);

  static TextStyle bodySmall(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.copyWith() ??
      const TextStyle(fontSize: 12);

  static TextStyle bodyMedium(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith() ??
      const TextStyle(fontSize: 14);

  static TextStyle bodyLarge(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge?.copyWith() ??
      const TextStyle(fontSize: 16);

  static TextStyle titleSmall(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall?.copyWith() ??
      const TextStyle(fontSize: 14);

  static TextStyle titleMedium(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith() ??
      const TextStyle(fontSize: 16);

  static TextStyle labelSmall(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall?.copyWith() ??
      const TextStyle(fontSize: 11);

  static TextStyle labelMedium(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith() ??
      const TextStyle(fontSize: 12);

  static TextStyle labelLarge(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge?.copyWith() ??
      const TextStyle(fontSize: 14);
}
