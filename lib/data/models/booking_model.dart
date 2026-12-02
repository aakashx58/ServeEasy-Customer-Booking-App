import 'package:equatable/equatable.dart';

/// Booking lifecycle statuses enforced by the business rules.
enum BookingStatus {
  pending('PENDING'),
  confirmed('CONFIRMED'),
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const BookingStatus(this.apiValue);
  final String apiValue;

  /// Only PENDING and CONFIRMED bookings can be cancelled by the customer.
  bool get canCancel =>
      this == BookingStatus.pending || this == BookingStatus.confirmed;

  bool get isUpcoming =>
      this == BookingStatus.pending ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.inProgress;

  String get displayLabel {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.inProgress:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  static BookingStatus fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'CONFIRMED':
        return BookingStatus.confirmed;
      case 'IN_PROGRESS':
        return BookingStatus.inProgress;
      case 'COMPLETED':
        return BookingStatus.completed;
      case 'CANCELLED':
        return BookingStatus.cancelled;
      case 'PENDING':
      default:
        return BookingStatus.pending;
    }
  }
}

/// Customer booking record returned by `/bookings` endpoints.
class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.providerName,
    required this.date,
    required this.slotLabel,
    required this.price,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  });

  final String id;
  final String serviceId;
  final String serviceName;
  final String providerName;
  final String date;
  final String slotLabel;
  final double price;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;

  bool get canCancel => status.canCancel;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().toUtc();
    return BookingModel(
      id: json['id'] as String? ?? '',
      serviceId: json['service_id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      providerName: json['provider_name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      slotLabel: json['slot_label'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: BookingStatus.fromApi(json['status'] as String?),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? now,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'service_id': serviceId,
    'service_name': serviceName,
    'provider_name': providerName,
    'date': date,
    'slot_label': slotLabel,
    'price': price,
    'status': status.apiValue,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'notes': notes,
  };

  BookingModel copyWith({BookingStatus? status, DateTime? updatedAt}) {
    return BookingModel(
      id: id,
      serviceId: serviceId,
      serviceName: serviceName,
      providerName: providerName,
      date: date,
      slotLabel: slotLabel,
      price: price,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    serviceId,
    serviceName,
    providerName,
    date,
    slotLabel,
    price,
    status,
    createdAt,
    updatedAt,
    notes,
  ];
}

/// Real-time WebSocket event pushed by `WS /ws/bookings`.
class BookingStatusEvent extends Equatable {
  const BookingStatusEvent({
    required this.bookingId,
    required this.status,
    required this.updatedAt,
  });

  final String bookingId;
  final BookingStatus status;
  final DateTime updatedAt;

  factory BookingStatusEvent.fromJson(Map<String, dynamic> json) {
    return BookingStatusEvent(
      bookingId: json['booking_id'] as String? ?? '',
      status: BookingStatus.fromApi(json['status'] as String?),
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  @override
  List<Object?> get props => [bookingId, status, updatedAt];
}
