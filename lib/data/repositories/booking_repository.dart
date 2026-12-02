import 'package:dio/dio.dart';
import '../../core/cache/local_cache.dart';
import '../../core/network/api_exception.dart';
import '../models/booking_model.dart';

class BookingListResult {
  const BookingListResult({required this.items, required this.fromCache});

  final List<BookingModel> items;
  final bool fromCache;
}

class BookingRepository {
  BookingRepository({required this._dio, required this._cache});

  final Dio _dio;
  final LocalCache _cache;

  Future<BookingListResult> getMyBookings({
    String? statusFilter,
    bool isOffline = false,
  }) async {
    if (isOffline) {
      return BookingListResult(items: _cache.readBookings(), fromCache: true);
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/bookings/me',
        queryParameters: {
          if (statusFilter != null && statusFilter.isNotEmpty)
            'status': statusFilter,
        },
      );
      final raw = response.data?['items'] as List<dynamic>? ?? const [];
      final items = raw
          .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (statusFilter == null || statusFilter.isEmpty) {
        await _cache.saveBookings(items);
      }
      return BookingListResult(items: items, fromCache: false);
    } on DioException catch (e) {
      final cached = _cache.readBookings();
      if (cached.isNotEmpty &&
          (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout)) {
        return BookingListResult(items: cached, fromCache: true);
      }
      throw ApiException.fromDioException(e);
    }
  }

  Future<BookingModel> getBookingDetail(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/bookings/$id');
      return BookingModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      final cached = _cache.readBookings().where((b) => b.id == id).firstOrNull;
      if (cached != null) return cached;
      throw ApiException.fromDioException(e);
    }
  }

  Future<BookingModel> createBooking({
    required String serviceId,
    required String date,
    required String slotId,
    required String slotLabel,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/bookings',
        data: {
          'service_id': serviceId,
          'date': date,
          'slot_id': slotId,
          'slot_label': slotLabel,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      final created = BookingModel.fromJson(response.data ?? const {});
      final current = _cache.readBookings();
      await _cache.saveBookings([created, ...current]);
      return created;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<BookingModel> cancelBooking(BookingModel booking) async {
    if (!booking.canCancel) {
      throw const ApiException(
        statusCode: 400,
        message: 'Only PENDING or CONFIRMED bookings can be cancelled.',
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/bookings/${booking.id}/cancel',
      );
      final updated = BookingModel.fromJson(response.data ?? const {});
      final cached = _cache.readBookings();
      final next = cached.map((b) => b.id == updated.id ? updated : b).toList();
      await _cache.saveBookings(next);
      return updated;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> applyLiveStatusEvent(BookingStatusEvent event) async {
    final cached = _cache.readBookings();
    final updated = cached.map((b) {
      if (b.id == event.bookingId) {
        return b.copyWith(status: event.status, updatedAt: event.updatedAt);
      }
      return b;
    }).toList();
    await _cache.saveBookings(updated);
  }
}
