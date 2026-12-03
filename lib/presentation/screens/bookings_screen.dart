import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../data/models/booking_model.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../widgets/adaptive_split_layout.dart';
import '../widgets/booking_status_badge.dart';
import '../widgets/floating_dock_nav.dart';
import '../widgets/state_views.dart';
import 'booking_detail_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  String? _selectedIdForTablet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppLabel.myBookings),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  labelStyle: AppTypography.labelLarge(context)
                      .copyWith(fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(text: AppLabel.upcoming),
                    Tab(text: AppLabel.completed),
                    Tab(text: AppLabel.cancelled),
                  ],
                ),
              ),
            ),
          ),
        ),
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

            final selectedBooking = _selectedIdForTablet != null
                ? state.bookings
                    .where((b) => b.id == _selectedIdForTablet)
                    .firstOrNull
                : null;

            return AdaptiveSplitLayout(
              master: TabBarView(
                children: [
                  _BookingTabList(
                    bookings: state.upcoming,
                    emptyTitle: AppLabel.noUpcomingBookings,
                    emptySubtitle: AppLabel.noUpcomingSubtitle,
                    isOffline: isOffline,
                    onSelect: _onSelectBooking,
                  ),
                  _BookingTabList(
                    bookings: state.completed,
                    emptyTitle: AppLabel.noCompletedBookings,
                    emptySubtitle: AppLabel.noCompletedSubtitle,
                    isOffline: isOffline,
                    onSelect: _onSelectBooking,
                  ),
                  _BookingTabList(
                    bookings: state.cancelled,
                    emptyTitle: AppLabel.noCancelledBookings,
                    emptySubtitle: AppLabel.noCancelledSubtitle,
                    isOffline: isOffline,
                    onSelect: _onSelectBooking,
                  ),
                ],
              ),
              detail: selectedBooking != null
                  ? BookingDetailContent(booking: selectedBooking)
                  : null,
              emptyDetailPlaceholder: const Center(
                child: Text(AppLabel.selectBookingTimeline),
              ),
            );
          },
        ),
      ),
    );
  }

  void _onSelectBooking(BookingModel booking) {
    if (AdaptiveSplitLayout.isTablet(context)) {
      setState(() => _selectedIdForTablet = booking.id);
    } else {
      context.push('/bookings/${booking.id}');
    }
  }
}

class _BookingTabList extends StatelessWidget {
  const _BookingTabList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.isOffline,
    required this.onSelect,
  });

  final List<BookingModel> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  final bool isOffline;
  final ValueChanged<BookingModel> onSelect;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyStateView(
        icon: Icons.event_note_outlined,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<BookingsBloc>().add(
              LoadBookings(isOffline: isOffline, refresh: true),
            );
      },
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          FloatingDockNav.bottomClearance(context),
        ),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return _BookingCard(
            booking: booking,
            onTap: () => onSelect(booking),
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onTap});

  final BookingModel booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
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
                      style: AppTypography.cardTitle(context)
                          .copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  BookingStatusBadge(status: booking.status),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      booking.providerName,
                      style: AppTypography.bodySmall(context).copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    booking.date,
                    style: AppTypography.labelMedium(context),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.schedule_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      booking.slotLabel,
                      style: AppTypography.labelMedium(context),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '\$${booking.price.toStringAsFixed(0)}',
                    style: AppTypography.titleSmall(context).copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
