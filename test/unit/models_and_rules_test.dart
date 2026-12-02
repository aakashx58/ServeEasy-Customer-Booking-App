import 'package:flutter_test/flutter_test.dart';
import 'package:customer_booking_app/core/router/app_router.dart';
import 'package:customer_booking_app/data/models/booking_model.dart';
import 'package:customer_booking_app/data/models/service_model.dart';

void main() {
  group('Model parsing and business rules', () {
    test('ServiceModel parses nested location and fields', () {
      final service = ServiceModel.fromJson({
        'id': 'svc-1',
        'name': 'Deep Home Cleaning',
        'description': 'Full clean',
        'category': 'Cleaning',
        'price': 79,
        'duration_minutes': 180,
        'is_active': true,
        'location': {
          'provider_name': 'SparklePro',
          'address': '210 Market St',
          'lat': 37.7897,
          'lng': -122.4014,
        },
      });

      expect(service.id, 'svc-1');
      expect(service.price, 79.0);
      expect(service.isActive, isTrue);
      expect(service.location.providerName, 'SparklePro');
      expect(service.location.lat, 37.7897);
    });

    test('BookingStatus.canCancel allows only PENDING and CONFIRMED', () {
      expect(BookingStatus.pending.canCancel, isTrue);
      expect(BookingStatus.confirmed.canCancel, isTrue);
      expect(BookingStatus.inProgress.canCancel, isFalse);
      expect(BookingStatus.completed.canCancel, isFalse);
      expect(BookingStatus.cancelled.canCancel, isFalse);
    });

    test('BookingStatusEvent parses WebSocket payload', () {
      final event = BookingStatusEvent.fromJson({
        'booking_id': 'bk-101',
        'status': 'IN_PROGRESS',
        'updated_at': '2026-12-01T10:30:00Z',
      });

      expect(event.bookingId, 'bk-101');
      expect(event.status, BookingStatus.inProgress);
      expect(event.updatedAt.year, 2026);
    });

    test('parseDeepLinkPath extracts booking route from serveeasy://', () {
      expect(
        parseDeepLinkPath('serveeasy://bookings/bk-101'),
        '/bookings/bk-101',
      );
      expect(parseDeepLinkPath('https://example.com'), isNull);
    });
  });
}
