import 'package:equatable/equatable.dart';
import '../../data/models/booking_model.dart';

abstract class BookingsEvent extends Equatable {
  const BookingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadBookings extends BookingsEvent {
  const LoadBookings({this.isOffline = false, this.refresh = false});
  final bool isOffline;
  final bool refresh;

  @override
  List<Object?> get props => [isOffline, refresh];
}

class CreateBookingRequested extends BookingsEvent {
  const CreateBookingRequested({
    required this.serviceId,
    required this.date,
    required this.slotId,
    required this.slotLabel,
    this.notes,
  });

  final String serviceId;
  final String date;
  final String slotId;
  final String slotLabel;
  final String? notes;

  @override
  List<Object?> get props => [serviceId, date, slotId, slotLabel, notes];
}

class CancelBookingRequested extends BookingsEvent {
  const CancelBookingRequested(this.booking);
  final BookingModel booking;

  @override
  List<Object?> get props => [booking];
}

class BookingStatusPushed extends BookingsEvent {
  const BookingStatusPushed(this.statusEvent);
  final BookingStatusEvent statusEvent;

  @override
  List<Object?> get props => [statusEvent];
}

class ClearBookingsRequested extends BookingsEvent {
  const ClearBookingsRequested();
}
