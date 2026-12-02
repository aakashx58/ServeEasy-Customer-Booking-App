import 'package:dio/dio.dart';
import '../../core/cache/local_cache.dart';
import '../../core/network/api_exception.dart';
import '../models/service_model.dart';
import '../models/time_slot_model.dart';

class ServicePageResult {
  const ServicePageResult({
    required this.items,
    required this.hasMore,
    required this.fromCache,
  });

  final List<ServiceModel> items;
  final bool hasMore;
  final bool fromCache;
}

class ServiceRepository {
  ServiceRepository({required this._dio, required this._cache});

  final Dio _dio;
  final LocalCache _cache;

  Future<ServicePageResult> getServices({
    int page = 1,
    int size = 10,
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? lat,
    double? lng,
    bool isOffline = false,
  }) async {
    if (isOffline) {
      return ServicePageResult(
        items: _filterCached(
          _cache.readServices(),
          query: query,
          category: category,
          minPrice: minPrice,
          maxPrice: maxPrice,
        ),
        hasMore: false,
        fromCache: true,
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/services',
        queryParameters: {
          'page': page,
          'size': size,
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (category != null && category.isNotEmpty && category != 'All')
            'category': category,
          'min_price': ?minPrice,
          'max_price': ?maxPrice,
          'lat': ?lat,
          'lng': ?lng,
        },
      );
      final data = response.data ?? const {};
      final rawItems = data['items'] as List<dynamic>? ?? const [];
      final items = rawItems
          .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (page == 1 &&
          (query == null || query.isEmpty) &&
          (category == null || category == 'All')) {
        await _cache.saveServices(items);
      }

      return ServicePageResult(
        items: items,
        hasMore: data['has_more'] as bool? ?? false,
        fromCache: false,
      );
    } on DioException catch (e) {
      final cached = _cache.readServices();
      if (cached.isNotEmpty &&
          (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout)) {
        return ServicePageResult(
          items: _filterCached(
            cached,
            query: query,
            category: category,
            minPrice: minPrice,
            maxPrice: maxPrice,
          ),
          hasMore: false,
          fromCache: true,
        );
      }
      throw ApiException.fromDioException(e);
    }
  }

  Future<ServiceModel> getServiceDetail(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/services/$id');
      return ServiceModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<TimeSlotModel>> getAvailableSlots({
    required String serviceId,
    required String date,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/services/$serviceId/slots',
        queryParameters: {'date': date},
      );
      final raw = response.data?['slots'] as List<dynamic>? ?? const [];
      return raw
          .map((e) => TimeSlotModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  List<ServiceModel> _filterCached(
    List<ServiceModel> cached, {
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) {
    return cached.where((s) {
      if (query != null &&
          query.trim().isNotEmpty &&
          !s.name.toLowerCase().contains(query.trim().toLowerCase())) {
        return false;
      }
      if (category != null && category != 'All' && s.category != category) {
        return false;
      }
      if (minPrice != null && s.price < minPrice) return false;
      if (maxPrice != null && s.price > maxPrice) return false;
      return true;
    }).toList();
  }
}
