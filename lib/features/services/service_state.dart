import 'package:equatable/equatable.dart';
import '../../data/models/service_model.dart';
import 'service_event.dart';

enum ServiceStatus { initial, loading, loaded, empty, error }

class ServiceState extends Equatable {
  const ServiceState({
    this.status = ServiceStatus.initial,
    this.services = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.fromCache = false,
    this.query = '',
    this.category = 'All',
    this.minPrice,
    this.maxPrice,
    this.sortByDistance = false,
    this.priceSort = ServicePriceSort.none,
    this.userLat,
    this.userLng,
    this.errorMessage,
    this.locationWarning,
  });

  final ServiceStatus status;
  final List<ServiceModel> services;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool fromCache;
  final String query;
  final String category;
  final double? minPrice;
  final double? maxPrice;
  final bool sortByDistance;
  final ServicePriceSort priceSort;
  final double? userLat;
  final double? userLng;
  final String? errorMessage;
  final String? locationWarning;

  ServiceState copyWith({
    ServiceStatus? status,
    List<ServiceModel>? services,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? fromCache,
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    bool clearPriceFilter = false,
    bool? sortByDistance,
    ServicePriceSort? priceSort,
    double? userLat,
    double? userLng,
    String? errorMessage,
    String? locationWarning,
    bool clearLocationWarning = false,
  }) {
    return ServiceState(
      status: status ?? this.status,
      services: services ?? this.services,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      fromCache: fromCache ?? this.fromCache,
      query: query ?? this.query,
      category: category ?? this.category,
      minPrice: clearPriceFilter ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPriceFilter ? null : (maxPrice ?? this.maxPrice),
      sortByDistance: sortByDistance ?? this.sortByDistance,
      priceSort: priceSort ?? this.priceSort,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      errorMessage: errorMessage,
      locationWarning: clearLocationWarning
          ? null
          : (locationWarning ?? this.locationWarning),
    );
  }

  @override
  List<Object?> get props => [
    status,
    services,
    page,
    hasMore,
    isLoadingMore,
    fromCache,
    query,
    category,
    minPrice,
    maxPrice,
    sortByDistance,
    priceSort,
    userLat,
    userLng,
    errorMessage,
    locationWarning,
  ];
}
