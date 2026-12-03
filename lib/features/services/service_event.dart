import 'package:equatable/equatable.dart';

abstract class ServiceEvent extends Equatable {
  const ServiceEvent();

  @override
  List<Object?> get props => [];
}

class LoadServices extends ServiceEvent {
  const LoadServices({this.isOffline = false, this.refresh = false});
  final bool isOffline;
  final bool refresh;

  @override
  List<Object?> get props => [isOffline, refresh];
}

class LoadMoreServices extends ServiceEvent {
  const LoadMoreServices({this.isOffline = false});
  final bool isOffline;

  @override
  List<Object?> get props => [isOffline];
}

class SearchServicesChanged extends ServiceEvent {
  const SearchServicesChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class FilterServicesChanged extends ServiceEvent {
  const FilterServicesChanged({this.category, this.minPrice, this.maxPrice});

  final String? category;
  final double? minPrice;
  final double? maxPrice;

  @override
  List<Object?> get props => [category, minPrice, maxPrice];
}

class ToggleSortByDistance extends ServiceEvent {
  const ToggleSortByDistance();
}

enum ServicePriceSort { none, lowToHigh, highToLow }

class ChangePriceSort extends ServiceEvent {
  const ChangePriceSort(this.sort);
  final ServicePriceSort sort;

  @override
  List<Object?> get props => [sort];
}
