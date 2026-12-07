import 'dart:async';
import 'dart:math';
import 'package:dio/dio.dart';
import '../../data/models/booking_model.dart';
import '../../core/utils/app_logger.dart';

/// In-app Mock API interceptor implementing the Section 3.6 contract.
///
/// Simulates realistic latency, pagination, distance sorting, slot conflicts (409),
/// validation errors (400), expired tokens (401), 404s, and server errors (500),
/// and emits live booking status updates to [mockWsController].
class MockApiInterceptor extends Interceptor {
  MockApiInterceptor({this._latency = const Duration(milliseconds: 350)}) {
    _seedData();
  }

  final Duration _latency;
  final StreamController<BookingStatusEvent> mockWsController =
      StreamController<BookingStatusEvent>.broadcast();

  final List<Map<String, dynamic>> _services = [];
  final List<Map<String, dynamic>> _bookings = [];
  final Set<String> _takenSlots = {'slot-1000-1'};
  int _bookingSeq = 104;

  static const String demoEmail = 'customer@serveeasy.app';
  static const String demoPassword = 'password123';
  static const String expiredTokenTrigger = 'expired_token';

  void _seedData() {
    _services.addAll([
      {
        'id': 'svc-1',
        'name': 'Deep Home Cleaning',
        'description':
            'Thorough 3-hour apartment and home deep clean including kitchen, bathrooms, and eco-friendly sanitization.',
        'category': 'Cleaning',
        'price': 79.0,
        'duration_minutes': 180,
        'is_active': true,
        'rating': 4.9,
        'image_url':
            'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=600&q=80',
        'location': {
          'provider_name': 'SparklePro Cleaners',
          'address': '210 Market St, San Francisco, CA',
          'lat': 37.7897,
          'lng': -122.4014,
        },
      },
      {
        'id': 'svc-2',
        'name': 'AC & HVAC Tune-Up',
        'description':
            'Complete air conditioning inspection, filter replacement, coil cleaning, and refrigerant pressure check.',
        'category': 'Repair',
        'price': 95.0,
        'duration_minutes': 90,
        'is_active': true,
        'rating': 4.7,
        'image_url':
            'https://images.unsplash.com/photo-1581094794329-c8112a89af12?w=600',
        'location': {
          'provider_name': 'CoolBreeze Techs',
          'address': '450 Mission St, San Francisco, CA',
          'lat': 37.7910,
          'lng': -122.3968,
        },
      },
      {
        'id': 'svc-3',
        'name': 'Express Plumbing Fix',
        'description':
            'Fast diagnostics and repair for leaky faucets, clogged drains, and pipe fittings.',
        'category': 'Plumbing',
        'price': 65.0,
        'duration_minutes': 60,
        'is_active': true,
        'rating': 4.8,
        'image_url':
            'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=600',
        'location': {
          'provider_name': 'RapidPipe Services',
          'address': '888 Howard St, San Francisco, CA',
          'lat': 37.7815,
          'lng': -122.4045,
        },
      },
      {
        'id': 'svc-4',
        'name': 'Smart Home Electrical Setup',
        'description':
            'Licensed electrician installation for smart switches, dimmers, and EV charger outlets.',
        'category': 'Electrical',
        'price': 120.0,
        'duration_minutes': 120,
        'is_active': true,
        'rating': 4.9,
        'image_url':
            'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=600',
        'location': {
          'provider_name': 'VoltCraft Studio',
          'address': '1355 Market St, San Francisco, CA',
          'lat': 37.7765,
          'lng': -122.4168,
        },
      },
      {
        'id': 'svc-5',
        'name': 'Swedish Relaxation Massage',
        'description':
            'Certified mobile therapist brings table, heated oils, and calming aromatics to your home.',
        'category': 'Wellness',
        'price': 110.0,
        'duration_minutes': 75,
        'is_active': true,
        'rating': 4.95,
        'image_url':
            'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=600',
        'location': {
          'provider_name': 'ZenTouch Mobile Spa',
          'address': '600 Montgomery St, San Francisco, CA',
          'lat': 37.7946,
          'lng': -122.4030,
        },
      },
      {
        'id': 'svc-6',
        'name': 'Seasonal Carpet Steam (Unavailable)',
        'description':
            'Heavy-duty hot-water extraction carpet cleaning. Currently paused for equipment maintenance.',
        'category': 'Cleaning',
        'price': 89.0,
        'duration_minutes': 120,
        'is_active': false,
        'rating': 4.5,
        'image_url':
            'https://images.unsplash.com/photo-1558317374-067fb5f30001?w=600',
        'location': {
          'provider_name': 'SparklePro Cleaners',
          'address': '210 Market St, San Francisco, CA',
          'lat': 37.7897,
          'lng': -122.4014,
        },
      },
      {
        'id': 'svc-7',
        'name': 'Interior Wall Painting',
        'description':
            'Low-VOC matte or satin interior painting for bedrooms, living rooms, and hallways.',
        'category': 'Repair',
        'price': 145.0,
        'duration_minutes': 240,
        'is_active': true,
        'rating': 4.85,
        'image_url':
            'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=600',
        'location': {
          'provider_name': 'ColorCraft Painters',
          'address': '740 Valencia St, San Francisco, CA',
          'lat': 37.7610,
          'lng': -122.4218,
        },
      },
      {
        'id': 'svc-8',
        'name': 'Balcony & Garden Care',
        'description':
            'Pruning, soil refresh, seasonal planting, and patio pressure-wash tidy up.',
        'category': 'Cleaning',
        'price': 70.0,
        'duration_minutes': 90,
        'is_active': true,
        'rating': 4.75,
        'image_url':
            'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
        'location': {
          'provider_name': 'GreenThumb Crew',
          'address': '1900 Folsom St, San Francisco, CA',
          'lat': 37.7672,
          'lng': -122.4148,
        },
      },
    ]);

    final now = DateTime.now().toUtc();
    _bookings.addAll([
      {
        'id': 'bk-101',
        'service_id': 'svc-1',
        'service_name': 'Deep Home Cleaning',
        'provider_name': 'SparklePro Cleaners',
        'date': now
            .add(const Duration(days: 1))
            .toIso8601String()
            .split('T')[0],
        'slot_label': '10:00 - 11:00',
        'price': 79.0,
        'status': 'CONFIRMED',
        'created_at': now.subtract(const Duration(hours: 4)).toIso8601String(),
        'updated_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'notes': 'Ring doorbell twice; pet-friendly supplies please.',
      },
      {
        'id': 'bk-102',
        'service_id': 'svc-3',
        'service_name': 'Express Plumbing Fix',
        'provider_name': 'RapidPipe Services',
        'date': now
            .add(const Duration(days: 2))
            .toIso8601String()
            .split('T')[0],
        'slot_label': '14:00 - 15:00',
        'price': 65.0,
        'status': 'PENDING',
        'created_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'updated_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'notes': 'Kitchen sink trap is dripping.',
      },
      {
        'id': 'bk-103',
        'service_id': 'svc-2',
        'service_name': 'AC & HVAC Tune-Up',
        'provider_name': 'CoolBreeze Techs',
        'date': now
            .subtract(const Duration(days: 5))
            .toIso8601String()
            .split('T')[0],
        'slot_label': '09:00 - 10:30',
        'price': 95.0,
        'status': 'COMPLETED',
        'created_at': now.subtract(const Duration(days: 6)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 5)).toIso8601String(),
        'notes': null,
      },
    ]);
  }

  /// Trigger a simulated admin status update over the mock WebSocket.
  void simulateStatusChange(String bookingId, BookingStatus nextStatus) {
    final idx = _bookings.indexWhere((b) => b['id'] == bookingId);
    final now = DateTime.now().toUtc();
    if (idx != -1) {
      _bookings[idx]['status'] = nextStatus.apiValue;
      _bookings[idx]['updated_at'] = now.toIso8601String();
    }
    mockWsController.add(
      BookingStatusEvent(
        bookingId: bookingId,
        status: nextStatus,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future<void>.delayed(_latency);

    final path = options.path;
    final method = options.method.toUpperCase();
    final authHeader = options.headers['Authorization'] as String?;

    // Simulated 500 trigger
    if (options.queryParameters['simulate_error'] == '500') {
      return handler.reject(
        _dioError(options, 500, 'Internal server error (simulated).'),
      );
    }

    // Simulated 401 trigger for expired token
    if (authHeader != null && authHeader.contains(expiredTokenTrigger)) {
      return handler.reject(
        _dioError(options, 401, 'Session expired. Please sign in again.'),
      );
    }

    try {
      if (method == 'POST' && path == '/auth/login') {
        return handler.resolve(_handleLogin(options));
      }
      if (method == 'POST' && path == '/auth/register') {
        return handler.resolve(_handleRegister(options));
      }
      if (method == 'GET' && path == '/services') {
        return handler.resolve(_handleGetServices(options));
      }
      if (method == 'GET' && RegExp(r'^/services/[^/]+$').hasMatch(path)) {
        final id = path.split('/').last;
        return handler.resolve(_handleGetServiceDetail(options, id));
      }
      if (method == 'GET' &&
          RegExp(r'^/services/[^/]+/slots$').hasMatch(path)) {
        final id = path.split('/')[2];
        return handler.resolve(_handleGetSlots(options, id));
      }
      if (method == 'POST' && path == '/bookings') {
        return handler.resolve(_handleCreateBooking(options));
      }
      if (method == 'GET' && path == '/bookings/me') {
        return handler.resolve(_handleGetMyBookings(options));
      }
      if (method == 'GET' && RegExp(r'^/bookings/[^/]+$').hasMatch(path)) {
        final id = path.split('/').last;
        return handler.resolve(_handleGetBookingDetail(options, id));
      }
      if (method == 'POST' &&
          RegExp(r'^/bookings/[^/]+/cancel$').hasMatch(path)) {
        final id = path.split('/')[2];
        return handler.resolve(_handleCancelBooking(options, id));
      }
      if (method == 'POST' && path == '/devices') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'registered': true},
          ),
        );
      }

      return handler.reject(_dioError(options, 404, 'Endpoint not found.'));
    } on DioException catch (e) {
      return handler.reject(e);
    } catch (e) {
      AppLogger.e('MockApiInterceptor unexpected error', e);
      return handler.reject(
        _dioError(options, 500, 'Unexpected mock server error.'),
      );
    }
  }

  Response<dynamic> _handleLogin(RequestOptions options) {
    final body = options.data as Map<String, dynamic>? ?? {};
    final email = (body['email'] as String? ?? '').trim();
    final password = body['password'] as String? ?? '';
    if (!email.contains('@') || password.length < 8) {
      throw _dioError(
        options,
        400,
        'Invalid email format or password shorter than 8 characters.',
      );
    }
    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'access_token': 'eyJhbGciOiJIUzI1NiJ9.mock_serveeasy_token.signature',
        'expires_in': 3600,
        'user': {'id': 'usr-1', 'name': email.split('@').first, 'email': email},
      },
    );
  }

  Response<dynamic> _handleRegister(RequestOptions options) {
    final body = options.data as Map<String, dynamic>? ?? {};
    final name = (body['name'] as String? ?? '').trim();
    final email = (body['email'] as String? ?? '').trim();
    final password = body['password'] as String? ?? '';
    if (name.isEmpty || !email.contains('@') || password.length < 8) {
      throw _dioError(options, 400, 'Validation failed for registration.');
    }
    return Response(
      requestOptions: options,
      statusCode: 201,
      data: {
        'access_token': 'eyJhbGciOiJIUzI1NiJ9.mock_serveeasy_token.signature',
        'expires_in': 3600,
        'user': {'id': 'usr-1', 'name': name, 'email': email},
      },
    );
  }

  Response<dynamic> _handleGetServices(RequestOptions options) {
    final qp = options.queryParameters;
    final page = int.tryParse('${qp['page'] ?? 1}') ?? 1;
    final size = int.tryParse('${qp['size'] ?? 10}') ?? 10;
    final query = (qp['q'] as String? ?? '').trim().toLowerCase();
    final category = (qp['category'] as String? ?? '').trim();
    final minPrice = double.tryParse('${qp['min_price'] ?? ''}');
    final maxPrice = double.tryParse('${qp['max_price'] ?? ''}');
    final lat = double.tryParse('${qp['lat'] ?? ''}');
    final lng = double.tryParse('${qp['lng'] ?? ''}');

    var filtered = _services
        .map((raw) {
          final item = Map<String, dynamic>.from(raw);
          if (lat != null && lng != null) {
            final loc = item['location'] as Map<String, dynamic>;
            item['distance_km'] = _haversineKm(
              lat,
              lng,
              (loc['lat'] as num).toDouble(),
              (loc['lng'] as num).toDouble(),
            );
          }
          return item;
        })
        .where((item) {
          if (query.isNotEmpty &&
              !(item['name'] as String).toLowerCase().contains(query)) {
            return false;
          }
          if (category.isNotEmpty &&
              category != 'All' &&
              item['category'] != category) {
            return false;
          }
          final price = (item['price'] as num).toDouble();
          if (minPrice != null && price < minPrice) return false;
          if (maxPrice != null && price > maxPrice) return false;
          return true;
        })
        .toList();

    if (lat != null && lng != null) {
      filtered.sort(
        (a, b) => ((a['distance_km'] as num?) ?? 999).compareTo(
          (b['distance_km'] as num?) ?? 999,
        ),
      );
    }

    final start = (page - 1) * size;
    final paged = start >= filtered.length
        ? <Map<String, dynamic>>[]
        : filtered.sublist(start, min(start + size, filtered.length));

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'items': paged,
        'page': page,
        'size': size,
        'total': filtered.length,
        'has_more': start + paged.length < filtered.length,
      },
    );
  }

  Response<dynamic> _handleGetServiceDetail(RequestOptions options, String id) {
    final found = _services.where((s) => s['id'] == id).firstOrNull;
    if (found == null) {
      throw _dioError(options, 404, 'Service not found.');
    }
    return Response(requestOptions: options, statusCode: 200, data: found);
  }

  Response<dynamic> _handleGetSlots(RequestOptions options, String serviceId) {
    final service = _services.where((s) => s['id'] == serviceId).firstOrNull;
    if (service == null) {
      throw _dioError(options, 404, 'Service not found.');
    }
    final slots = [
      {
        'id': 'slot-0900',
        'start_time': '09:00',
        'end_time': '10:00',
        'is_available': !_takenSlots.contains('slot-0900'),
      },
      {
        'id': 'slot-1000-1',
        'start_time': '10:00',
        'end_time': '11:00',
        'is_available': false, // triggers 409 if forced
      },
      {
        'id': 'slot-1130',
        'start_time': '11:30',
        'end_time': '12:30',
        'is_available': !_takenSlots.contains('slot-1130'),
      },
      {
        'id': 'slot-1400',
        'start_time': '14:00',
        'end_time': '15:00',
        'is_available': !_takenSlots.contains('slot-1400'),
      },
      {
        'id': 'slot-1600',
        'start_time': '16:00',
        'end_time': '17:00',
        'is_available': !_takenSlots.contains('slot-1600'),
      },
    ];
    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'slots': slots},
    );
  }

  Response<dynamic> _handleCreateBooking(RequestOptions options) {
    final body = options.data as Map<String, dynamic>? ?? {};
    final serviceId = body['service_id'] as String? ?? '';
    final slotId = body['slot_id'] as String? ?? '';
    final date = body['date'] as String? ?? '';
    final slotLabel = body['slot_label'] as String? ?? '';
    final notes = body['notes'] as String?;

    final service = _services.where((s) => s['id'] == serviceId).firstOrNull;
    if (service == null) {
      throw _dioError(options, 404, 'Service not found.');
    }
    if (service['is_active'] != true) {
      throw _dioError(options, 400, 'This service is currently unavailable.');
    }
    if (_takenSlots.contains('$date:$slotId') || slotId == 'slot-1000-1') {
      throw _dioError(
        options,
        409,
        'This time slot was just booked by another customer.',
      );
    }

    _takenSlots.add('$date:$slotId');
    final now = DateTime.now().toUtc();
    final id = 'bk-${_bookingSeq++}';
    final loc = service['location'] as Map<String, dynamic>;
    final booking = <String, dynamic>{
      'id': id,
      'service_id': serviceId,
      'service_name': service['name'],
      'provider_name': loc['provider_name'],
      'date': date,
      'slot_label': slotLabel,
      'price': service['price'],
      'status': 'PENDING',
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
      'notes': notes,
    };
    _bookings.insert(0, booking);

    // Simulate admin confirming the booking over WebSocket 4 seconds later.
    Timer(const Duration(seconds: 4), () {
      if (_bookings.any((b) => b['id'] == id && b['status'] == 'PENDING')) {
        simulateStatusChange(id, BookingStatus.confirmed);
      }
    });

    return Response(requestOptions: options, statusCode: 201, data: booking);
  }

  Response<dynamic> _handleGetMyBookings(RequestOptions options) {
    final statusFilter = (options.queryParameters['status'] as String? ?? '')
        .toUpperCase();
    final filtered = _bookings.where((b) {
      if (statusFilter.isEmpty) return true;
      if (statusFilter == 'UPCOMING') {
        return b['status'] == 'PENDING' ||
            b['status'] == 'CONFIRMED' ||
            b['status'] == 'IN_PROGRESS';
      }
      return b['status'] == statusFilter;
    }).toList();

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'items': filtered, 'total': filtered.length},
    );
  }

  Response<dynamic> _handleGetBookingDetail(RequestOptions options, String id) {
    final found = _bookings.where((b) => b['id'] == id).firstOrNull;
    if (found == null) {
      throw _dioError(options, 404, 'Booking not found.');
    }
    return Response(requestOptions: options, statusCode: 200, data: found);
  }

  Response<dynamic> _handleCancelBooking(RequestOptions options, String id) {
    final idx = _bookings.indexWhere((b) => b['id'] == id);
    if (idx == -1) {
      throw _dioError(options, 404, 'Booking not found.');
    }
    final currentStatus = BookingStatus.fromApi(
      _bookings[idx]['status'] as String?,
    );
    if (!currentStatus.canCancel) {
      throw _dioError(
        options,
        400,
        'Only PENDING or CONFIRMED bookings can be cancelled.',
      );
    }
    final now = DateTime.now().toUtc();
    _bookings[idx]['status'] = BookingStatus.cancelled.apiValue;
    _bookings[idx]['updated_at'] = now.toIso8601String();
    return Response(
      requestOptions: options,
      statusCode: 200,
      data: _bookings[idx],
    );
  }

  DioException _dioError(RequestOptions options, int statusCode, String msg) {
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: statusCode,
        data: {'message': msg, 'status': statusCode},
      ),
    );
  }

  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return double.parse((r * c).toStringAsFixed(2));
  }

  double _deg2rad(double deg) => deg * (pi / 180.0);

  void dispose() {
    mockWsController.close();
  }
}
