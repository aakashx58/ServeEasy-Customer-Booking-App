import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:customer_booking_app/core/cache/local_cache.dart';
import 'package:customer_booking_app/core/network/api_exception.dart';
import 'package:customer_booking_app/data/models/booking_model.dart';
import 'package:customer_booking_app/data/models/service_model.dart';
import 'package:customer_booking_app/data/repositories/booking_repository.dart';
import 'package:customer_booking_app/data/repositories/service_repository.dart';
import 'package:customer_booking_app/features/bookings/bookings_bloc.dart';
import 'package:customer_booking_app/features/bookings/bookings_event.dart';
import 'package:customer_booking_app/features/bookings/bookings_state.dart';

class MockDio extends Mock implements Dio {}

class MockLocalCache extends Mock implements LocalCache {}

class MockBookingRepository extends Mock implements BookingRepository {}

BookingModel _makeBooking(String id, BookingStatus status) {
  final now = DateTime.utc(2026, 12, 1);
  return BookingModel(
    id: id,
    serviceId: 'svc-1',
    serviceName: 'Deep Home Cleaning',
    providerName: 'SparklePro',
    date: '2026-12-05',
    slotLabel: '10:00 - 11:00',
    price: 79.0,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('BookingRepository & BookingsBloc', () {
    late MockDio mockDio;
    late MockLocalCache mockCache;
    late BookingRepository bookingRepository;

    setUp(() {
      mockDio = MockDio();
      mockCache = MockLocalCache();
      bookingRepository = BookingRepository(dio: mockDio, cache: mockCache);
    });

    test('cancelBooking throws ApiException(400) for IN_PROGRESS booking', () {
      final inProgress = _makeBooking('bk-1', BookingStatus.inProgress);
      expect(
        () => bookingRepository.cancelBooking(inProgress),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400),
        ),
      );
      verifyNever(() => mockDio.post<dynamic>(any()));
    });

    test('ServiceRepository returns cached services when offline', () async {
      final serviceRepo = ServiceRepository(dio: mockDio, cache: mockCache);
      const cached = [
        ServiceModel(
          id: 'svc-1',
          name: 'Cached Cleaning',
          description: 'Desc',
          category: 'Cleaning',
          price: 50,
          durationMinutes: 60,
          isActive: true,
          location: ProviderLocation(
            providerName: 'SparklePro',
            address: 'Market St',
            lat: 37.78,
            lng: -122.4,
          ),
        ),
      ];
      when(() => mockCache.readServices()).thenReturn(cached);

      final result = await serviceRepo.getServices(isOffline: true);
      expect(result.fromCache, isTrue);
      expect(result.items, cached);
    });

    blocTest<BookingsBloc, BookingsState>(
      'BookingsBloc updates booking status in real time on BookingStatusPushed',
      build: () {
        final repo = MockBookingRepository();
        when(() => repo.getMyBookings(isOffline: false)).thenAnswer(
          (_) async => BookingListResult(
            items: [_makeBooking('bk-101', BookingStatus.pending)],
            fromCache: false,
          ),
        );
        when(() => repo.applyLiveStatusEvent(any())).thenAnswer((_) async {});
        return BookingsBloc(bookingRepository: repo);
      },
      setUp: () {
        registerFallbackValue(
          BookingStatusEvent(
            bookingId: 'bk-101',
            status: BookingStatus.confirmed,
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
        );
      },
      act: (bloc) async {
        bloc.add(const LoadBookings());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          BookingStatusPushed(
            BookingStatusEvent(
              bookingId: 'bk-101',
              status: BookingStatus.confirmed,
              updatedAt: DateTime.utc(2026, 12, 1, 12),
            ),
          ),
        );
      },
      expect: () => [
        isA<BookingsState>().having(
          (s) => s.status,
          'status',
          BookingsLoadStatus.loading,
        ),
        isA<BookingsState>()
            .having((s) => s.status, 'status', BookingsLoadStatus.loaded)
            .having(
              (s) => s.bookings.first.status,
              'first status',
              BookingStatus.pending,
            ),
        isA<BookingsState>().having(
          (s) => s.bookings.first.status,
          'updated status',
          BookingStatus.confirmed,
        ),
      ],
    );
  });
}
