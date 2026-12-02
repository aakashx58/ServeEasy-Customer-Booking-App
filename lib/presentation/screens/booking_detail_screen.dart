import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_label.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/booking_model.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Booking #$bookingId')),
      body: BlocBuilder<BookingsBloc, BookingsState>(
        builder: (context, state) {
          final booking = state.bookings
              .where((b) => b.id == bookingId)
              .firstOrNull;
          if (booking == null) {
            return const Center(child: Text(AppLabel.bookingNotFound));
          }
          return BookingDetailContent(booking: booking);
        },
      ),
    );
  }
}

/// Reusable booking detail panel used standalone and in iPad split-view.
class BookingDetailContent extends StatelessWidget {
  const BookingDetailContent({super.key, required this.booking});

  final BookingModel booking;

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppLabel.cancelBookingTitle),
        content: Text(
          'Are you sure you want to cancel ${booking.serviceName} on ${booking.date}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppLabel.keepBooking),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppLabel.yesCancel),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<BookingsBloc>().add(CancelBookingRequested(booking));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = context.watch<ConnectivityCubit>().state.isOnline;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking.serviceName,
                          style: AppTypography.sectionTitle(context),
                        ),
                      ),
                      _StatusChip(status: booking.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(booking.providerName),
                  const SizedBox(height: 8),
                  Text('${booking.date} • ${booking.slotLabel}'),
                  const SizedBox(height: 8),
                  Text(
                    '\$${booking.price.toStringAsFixed(2)}',
                    style: AppTypography.titleMedium(context).copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      'Notes: ${booking.notes}',
                      style: AppTypography.bodyMedium(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            AppLabel.statusTimeline,
            style: AppTypography.titleMedium(context)
                .copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _StatusTimeline(currentStatus: booking.status),
          const SizedBox(height: 12),
          Text(
            'Last updated: ${DateFormat.yMMMd().add_jm().format(booking.updatedAt.toLocal())}',
            style: AppTypography.bodySmall(context).copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (booking.canCancel) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isOnline ? () => _confirmCancel(context) : null,
                icon: const Icon(Icons.cancel_outlined),
                label: Text(
                  isOnline
                      ? AppLabel.cancelBooking
                      : AppLabel.offlineCannotCancel,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ),
          ],
          if (AppConfig.useMockApi &&
              booking.status != BookingStatus.completed &&
              booking.status != BookingStatus.cancelled) ...[
            const SizedBox(height: 16),
            _MockWsSimulatorBar(booking: booking),
          ],
        ],
      ),
    );
  }
}

class _MockWsSimulatorBar extends StatelessWidget {
  const _MockWsSimulatorBar({required this.booking});

  final BookingModel booking;

  BookingStatus? _nextStatus(BookingStatus current) {
    switch (current) {
      case BookingStatus.pending:
        return BookingStatus.confirmed;
      case BookingStatus.confirmed:
        return BookingStatus.inProgress;
      case BookingStatus.inProgress:
        return BookingStatus.completed;
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = _nextStatus(booking.status);
    if (next == null) return const SizedBox.shrink();
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(AppLabel.mockWsSimulate),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<DioClient>()
                    .mockApi
                    ?.simulateStatusChange(booking.id, next);
              },
              child: Text('→ ${next.displayLabel}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.currentStatus});

  final BookingStatus currentStatus;

  static const _steps = [
    BookingStatus.pending,
    BookingStatus.confirmed,
    BookingStatus.inProgress,
    BookingStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (currentStatus == BookingStatus.cancelled) {
      return ListTile(
        leading: Icon(Icons.cancel, color: theme.colorScheme.error),
        title: const Text(AppLabel.cancelledStatus),
        subtitle: const Text(AppLabel.bookingWasCancelled),
      );
    }

    final currentIndex = _steps.indexOf(currentStatus);
    return Column(
      children: List.generate(_steps.length, (i) {
        final step = _steps[i];
        final reached = i <= currentIndex;
        return ListTile(
          dense: true,
          leading: Icon(
            reached ? Icons.check_circle : Icons.radio_button_unchecked,
            color: reached
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
          title: Text(
            step.displayLabel,
            style: TextStyle(
              fontWeight: reached ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      }),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final color = switch (status) {
      BookingStatus.pending => colors.warning,
      BookingStatus.confirmed => theme.colorScheme.primary,
      BookingStatus.inProgress => theme.colorScheme.secondary,
      BookingStatus.completed => colors.success,
      BookingStatus.cancelled => theme.colorScheme.error,
    };
    return Chip(
      label: Text(
        status.displayLabel,
        style: AppTypography.labelMedium(context).copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
    );
  }
}
