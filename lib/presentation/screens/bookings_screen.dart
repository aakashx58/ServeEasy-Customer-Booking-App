import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../data/models/booking_model.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../widgets/adaptive_split_layout.dart';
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
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppLabel.myBookings),
          bottom: const TabBar(
            tabs: [
              Tab(text: AppLabel.upcoming),
              Tab(text: AppLabel.completed),
              Tab(text: AppLabel.cancelled),
            ],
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
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              title: Text(
                booking.serviceName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${booking.providerName}\n${booking.date} • ${booking.slotLabel}',
                ),
              ),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    booking.status.displayLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('\$${booking.price.toStringAsFixed(0)}'),
                ],
              ),
              onTap: () => onSelect(booking),
            ),
          );
        },
      ),
    );
  }
}
