import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/cache/local_cache.dart';
import '../../core/constants/app_label.dart';
import '../../core/platform/push_channel.dart';
import '../../data/models/service_model.dart';
import '../../data/models/time_slot_model.dart';
import '../../data/repositories/service_repository.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../theme/app_typography.dart';

class CreateBookingScreen extends StatefulWidget {
  const CreateBookingScreen({super.key, required this.service});

  final ServiceModel service;

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  List<TimeSlotModel> _slots = const [];
  TimeSlotModel? _selectedSlot;
  bool _loadingSlots = true;
  String? _slotsError;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String get _formattedDate => DateFormat('yyyy-MM-dd').format(_selectedDate);

  Future<void> _fetchSlots() async {
    setState(() {
      _loadingSlots = true;
      _slotsError = null;
      _selectedSlot = null;
    });
    try {
      final slots = await context.read<ServiceRepository>().getAvailableSlots(
            serviceId: widget.service.id,
            date: _formattedDate,
          );
      if (!mounted) return;
      setState(() {
        _slots = slots;
        _loadingSlots = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _slotsError = e.toString();
        _loadingSlots = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      await _fetchSlots();
    }
  }

  void _confirmBooking() {
    if (_selectedSlot == null) return;
    context.read<BookingsBloc>().add(
          CreateBookingRequested(
            serviceId: widget.service.id,
            date: _formattedDate,
            slotId: _selectedSlot!.id,
            slotLabel: _selectedSlot!.label,
            notes: _notesController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = context.watch<ConnectivityCubit>().state.isOnline;

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.bookService)),
      body: BlocListener<BookingsBloc, BookingsState>(
        listenWhen: (prev, curr) => prev.actionStatus != curr.actionStatus,
        listener: (context, state) async {
          if (state.actionStatus == BookingActionStatus.success &&
              state.lastCreatedBooking != null) {
            final booking = state.lastCreatedBooking!;
            final router = GoRouter.of(context);
            final pushChannel = context.read<PushChannel>();
            final notificationsEnabled =
                context.read<LocalCache>().readNotificationsEnabled();

            // Show real OS notification for the newly created booking.
            if (notificationsEnabled) {
              await pushChannel.showNotification(
                title: 'Booking Created',
                body:
                    '${booking.serviceName} on ${booking.date} (${booking.slotLabel})',
                bookingId: booking.id,
              );
            }

            router.go('/home');
            router.push('/bookings/${booking.id}');
          } else if (state.actionStatus == BookingActionStatus.failure &&
              state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionMessage!)),
            );
            _fetchSlots();
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: ListTile(
                title: Text(widget.service.name),
                subtitle: Text(widget.service.location.providerName),
                trailing: Text(
                  '\$${widget.service.price.toStringAsFixed(2)}',
                  style: AppTypography.titleMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(AppLabel.selectDate, style: AppTypography.titleMedium(context)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.date_range_outlined),
              label: Text(DateFormat('EEE, MMM d, yyyy').format(_selectedDate)),
            ),
            const SizedBox(height: 20),
            Text(
              AppLabel.availableTimeSlots,
              style: AppTypography.titleMedium(context),
            ),
            const SizedBox(height: 8),
            if (_loadingSlots)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_slotsError != null)
              Column(
                children: [
                  Text(
                    _slotsError!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  TextButton(
                    onPressed: _fetchSlots,
                    child: const Text(AppLabel.retry),
                  ),
                ],
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _slots.map((slot) {
                  final selected = _selectedSlot?.id == slot.id;
                  return ChoiceChip(
                    label: Text(slot.label),
                    selected: selected,
                    onSelected: slot.isAvailable
                        ? (_) => setState(() => _selectedSlot = slot)
                        : null,
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: AppLabel.notesLabel,
                hintText: AppLabel.notesHint,
              ),
            ),
            const SizedBox(height: 24),
            BlocBuilder<BookingsBloc, BookingsState>(
              builder: (context, state) {
                final submitting =
                    state.actionStatus == BookingActionStatus.submitting;
                return FilledButton(
                  onPressed:
                      (!isOnline || _selectedSlot == null || submitting)
                          ? null
                          : _confirmBooking,
                  child: submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(AppLabel.confirmBooking),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
