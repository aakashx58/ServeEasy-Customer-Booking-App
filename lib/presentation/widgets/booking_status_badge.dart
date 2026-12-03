import 'package:flutter/material.dart';
import '../../data/models/booking_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Resolves the semantic color for a [BookingStatus] from the active theme.
Color bookingStatusColor(BuildContext context, BookingStatus status) {
  final theme = Theme.of(context);
  final colors = AppColors.of(context);
  switch (status) {
    case BookingStatus.pending:
      return colors.warning;
    case BookingStatus.confirmed:
      return theme.colorScheme.primary;
    case BookingStatus.inProgress:
      return theme.colorScheme.secondary;
    case BookingStatus.completed:
      return colors.success;
    case BookingStatus.cancelled:
      return theme.colorScheme.error;
  }
}

/// Consistent status pill badge used across Bookings, Booking Detail, and Notifications.
class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final statusColor = bookingStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        status.displayLabel,
        style: AppTypography.labelSmall(context).copyWith(
          color: statusColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
