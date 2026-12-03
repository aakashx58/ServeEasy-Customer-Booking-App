import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_label.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../theme/app_typography.dart';
import '../widgets/booking_status_badge.dart';
import '../widgets/state_views.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.notifications)),
      body: BlocBuilder<BookingsBloc, BookingsState>(
        builder: (context, state) {
          if (state.status == BookingsLoadStatus.loading) {
            return const LoadingShimmerList();
          }
          if (state.status == BookingsLoadStatus.error) {
            return ErrorStateView(
              message: state.errorMessage ?? AppLabel.unableToLoadBookings,
              onRetry: () => context
                  .read<BookingsBloc>()
                  .add(LoadBookings(isOffline: isOffline)),
            );
          }
          if (state.bookings.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: AppLabel.notifications,
              subtitle: AppLabel.noNotificationsYet,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.bookings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final booking = state.bookings[index];
              final statusColor = bookingStatusColor(context, booking.status);
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withValues(alpha: 0.14),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      color: statusColor,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking.serviceName,
                          style: AppTypography.cardTitle(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      BookingStatusBadge(status: booking.status),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${booking.date} • ${booking.slotLabel}\nUpdated ${DateFormat.MMMd().add_jm().format(booking.updatedAt.toLocal())}',
                      style: AppTypography.bodySmall(context),
                    ),
                  ),
                  isThreeLine: true,
                  onTap: () => context.push('/bookings/${booking.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
