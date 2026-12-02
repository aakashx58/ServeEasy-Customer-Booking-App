import 'package:equatable/equatable.dart';
import '../../data/models/booking_model.dart';

enum BookingsLoadStatus { initial, loading, loaded, empty, error }

enum BookingActionStatus { idle, submitting, success, failure }

class BookingsState extends Equatable {
  const BookingsState({
    this.status = BookingsLoadStatus.initial,
    this.bookings = const [],
    this.fromCache = false,
    this.errorMessage,
    this.actionStatus = BookingActionStatus.idle,
    this.actionMessage,
    this.lastCreatedBooking,
  });

  final BookingsLoadStatus status;
  final List<BookingModel> bookings;
  final bool fromCache;
  final String? errorMessage;
  final BookingActionStatus actionStatus;
  final String? actionMessage;
  final BookingModel? lastCreatedBooking;

  List<BookingModel> get upcoming =>
      bookings.where((b) => b.status.isUpcoming).toList();

  List<BookingModel> get completed =>
      bookings.where((b) => b.status == BookingStatus.completed).toList();

  List<BookingModel> get cancelled =>
      bookings.where((b) => b.status == BookingStatus.cancelled).toList();

  BookingsState copyWith({
    BookingsLoadStatus? status,
    List<BookingModel>? bookings,
    bool? fromCache,
    String? errorMessage,
    BookingActionStatus? actionStatus,
    String? actionMessage,
    BookingModel? lastCreatedBooking,
  }) {
    return BookingsState(
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
      actionStatus: actionStatus ?? this.actionStatus,
      actionMessage: actionMessage,
      lastCreatedBooking: lastCreatedBooking ?? this.lastCreatedBooking,
    );
  }

  @override
  List<Object?> get props => [
    status,
    bookings,
    fromCache,
    errorMessage,
    actionStatus,
    actionMessage,
    lastCreatedBooking,
  ];
}
