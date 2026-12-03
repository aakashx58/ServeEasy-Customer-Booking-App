import 'package:bloc/bloc.dart';
import '../../core/network/api_exception.dart';
import '../../core/platform/keychain_channel.dart';
import '../../core/platform/location_channel.dart';
import '../../data/models/service_model.dart';
import '../../data/repositories/service_repository.dart';
import 'service_event.dart';
import 'service_state.dart';

class ServiceBloc extends Bloc<ServiceEvent, ServiceState> {
  ServiceBloc({
    required ServiceRepository serviceRepository,
    required this._locationChannel,
  }) : _repository = serviceRepository,
       super(const ServiceState()) {
    on<LoadServices>(_onLoadServices);
    on<LoadMoreServices>(_onLoadMoreServices);
    on<SearchServicesChanged>(_onSearchChanged);
    on<FilterServicesChanged>(_onFilterChanged);
    on<ToggleSortByDistance>(_onToggleSortByDistance);
    on<ChangePriceSort>(_onChangePriceSort);
  }

  final ServiceRepository _repository;
  final LocationChannel _locationChannel;

  Future<void> _onLoadServices(
    LoadServices event,
    Emitter<ServiceState> emit,
  ) async {
    if (!event.refresh && state.services.isEmpty) {
      emit(state.copyWith(status: ServiceStatus.loading));
    }

    try {
      final result = await _repository.getServices(
        page: 1,
        size: 10,
        query: state.query,
        category: state.category,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        lat: state.sortByDistance ? state.userLat : null,
        lng: state.sortByDistance ? state.userLng : null,
        isOffline: event.isOffline,
      );

      final items = _applyPriceSort(result.items, state.priceSort);
      emit(
        state.copyWith(
          status: items.isEmpty ? ServiceStatus.empty : ServiceStatus.loaded,
          services: items,
          page: 1,
          hasMore: result.hasMore,
          fromCache: result.fromCache,
          isLoadingMore: false,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(status: ServiceStatus.error, errorMessage: e.message),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ServiceStatus.error,
          errorMessage: 'Failed to load services.',
        ),
      );
    }
  }

  Future<void> _onLoadMoreServices(
    LoadMoreServices event,
    Emitter<ServiceState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore || event.isOffline) return;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.page + 1;
      final result = await _repository.getServices(
        page: nextPage,
        size: 10,
        query: state.query,
        category: state.category,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        lat: state.sortByDistance ? state.userLat : null,
        lng: state.sortByDistance ? state.userLng : null,
      );

      emit(
        state.copyWith(
          status: ServiceStatus.loaded,
          services: [...state.services, ...result.items],
          page: nextPage,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onSearchChanged(
    SearchServicesChanged event,
    Emitter<ServiceState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    add(const LoadServices());
  }

  Future<void> _onFilterChanged(
    FilterServicesChanged event,
    Emitter<ServiceState> emit,
  ) async {
    emit(
      state.copyWith(
        category: event.category ?? state.category,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        clearPriceFilter: event.minPrice == null && event.maxPrice == null,
      ),
    );
    add(const LoadServices());
  }

  Future<void> _onToggleSortByDistance(
    ToggleSortByDistance event,
    Emitter<ServiceState> emit,
  ) async {
    final nextSort = !state.sortByDistance;
    if (!nextSort) {
      emit(state.copyWith(sortByDistance: false, clearLocationWarning: true));
      add(const LoadServices());
      return;
    }

    try {
      final coords = await _locationChannel.getCurrentLocation();
      emit(
        state.copyWith(
          sortByDistance: true,
          priceSort: ServicePriceSort.none,
          userLat: coords.lat,
          userLng: coords.lng,
          clearLocationWarning: true,
        ),
      );
      add(const LoadServices());
    } on PlatformBridgeException catch (e) {
      emit(state.copyWith(sortByDistance: false, locationWarning: e.message));
    }
  }

  void _onChangePriceSort(
    ChangePriceSort event,
    Emitter<ServiceState> emit,
  ) {
    final sorted = _applyPriceSort(state.services, event.sort);
    emit(
      state.copyWith(
        priceSort: event.sort,
        sortByDistance: event.sort != ServicePriceSort.none
            ? false
            : state.sortByDistance,
        services: sorted,
      ),
    );
  }

  List<ServiceModel> _applyPriceSort(
    List<ServiceModel> items,
    ServicePriceSort sort,
  ) {
    if (sort == ServicePriceSort.none) return items;
    final copy = List<ServiceModel>.from(items);
    copy.sort((a, b) => sort == ServicePriceSort.lowToHigh
        ? a.price.compareTo(b.price)
        : b.price.compareTo(a.price));
    return copy;
  }
}
