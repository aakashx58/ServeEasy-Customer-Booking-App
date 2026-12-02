import 'dart:async';
import 'package:bloc/bloc.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/booking_ws_client.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';
import 'bookings_event.dart';
import 'bookings_state.dart';

class BookingsBloc extends Bloc<BookingsEvent, BookingsState> {
  BookingsBloc({
    required BookingRepository bookingRepository,
    BookingWsClient? wsClient,
  }) : _repository = bookingRepository,
       super(const BookingsState()) {
    on<LoadBookings>(_onLoadBookings);
    on<CreateBookingRequested>(_onCreateBooking);
    on<CancelBookingRequested>(_onCancelBooking);
    on<BookingStatusPushed>(_onStatusPushed);
    on<ClearBookingsRequested>(_onClearBookings);

    if (wsClient != null) {
      _wsSubscription = wsClient.events.listen((event) {
        add(BookingStatusPushed(event));
      });
    }
  }

  final BookingRepository _repository;
  StreamSubscription<BookingStatusEvent>? _wsSubscription;

  Future<void> _onLoadBookings(
    LoadBookings event,
    Emitter<BookingsState> emit,
  ) async {
    if (!event.refresh && state.bookings.isEmpty) {
      emit(state.copyWith(status: BookingsLoadStatus.loading));
    }
    try {
      final result = await _repository.getMyBookings(
        isOffline: event.isOffline,
      );
      emit(
        state.copyWith(
          status: result.items.isEmpty
              ? BookingsLoadStatus.empty
              : BookingsLoadStatus.loaded,
          bookings: result.items,
          fromCache: result.fromCache,
          actionStatus: BookingActionStatus.idle,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: BookingsLoadStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: BookingsLoadStatus.error,
          errorMessage: 'Failed to load bookings.',
        ),
      );
    }
  }

  Future<void> _onCreateBooking(
    CreateBookingRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: BookingActionStatus.submitting));
    try {
      final created = await _repository.createBooking(
        serviceId: event.serviceId,
        date: event.date,
        slotId: event.slotId,
        slotLabel: event.slotLabel,
        notes: event.notes,
      );
      final updated = [created, ...state.bookings];
      emit(
        state.copyWith(
          status: BookingsLoadStatus.loaded,
          bookings: updated,
          actionStatus: BookingActionStatus.success,
          actionMessage: 'Booking created!',
          lastCreatedBooking: created,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          actionStatus: BookingActionStatus.failure,
          actionMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          actionStatus: BookingActionStatus.failure,
          actionMessage: 'Could not create booking.',
        ),
      );
    }
  }

  Future<void> _onCancelBooking(
    CancelBookingRequested event,
    Emitter<BookingsState> emit,
  ) async {
    if (!event.booking.canCancel) {
      emit(
        state.copyWith(
          actionStatus: BookingActionStatus.failure,
          actionMessage: 'Only PENDING or CONFIRMED bookings can be cancelled.',
        ),
      );
      return;
    }

    emit(state.copyWith(actionStatus: BookingActionStatus.submitting));
    try {
      final updatedBooking = await _repository.cancelBooking(event.booking);
      final updatedList = state.bookings
          .map((b) => b.id == updatedBooking.id ? updatedBooking : b)
          .toList();
      emit(
        state.copyWith(
          status: BookingsLoadStatus.loaded,
          bookings: updatedList,
          actionStatus: BookingActionStatus.success,
          actionMessage: 'Booking cancelled.',
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          actionStatus: BookingActionStatus.failure,
          actionMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          actionStatus: BookingActionStatus.failure,
          actionMessage: 'Failed to cancel booking.',
        ),
      );
    }
  }

  Future<void> _onStatusPushed(
    BookingStatusPushed event,
    Emitter<BookingsState> emit,
  ) async {
    final push = event.statusEvent;
    await _repository.applyLiveStatusEvent(push);
    final updatedList = state.bookings.map((b) {
      if (b.id == push.bookingId) {
        return b.copyWith(status: push.status, updatedAt: push.updatedAt);
      }
      return b;
    }).toList();
    emit(state.copyWith(bookings: updatedList));
  }

  void _onClearBookings(
    ClearBookingsRequested event,
    Emitter<BookingsState> emit,
  ) {
    emit(const BookingsState());
  }

  @override
  Future<void> close() {
    _wsSubscription?.cancel();
    return super.close();
  }
}
