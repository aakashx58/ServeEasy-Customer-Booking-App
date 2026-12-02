import 'package:equatable/equatable.dart';

/// Provider location coordinates and address for a service.
class ProviderLocation extends Equatable {
  const ProviderLocation({
    required this.providerName,
    required this.address,
    required this.lat,
    required this.lng,
  });

  final String providerName;
  final String address;
  final double lat;
  final double lng;

  factory ProviderLocation.fromJson(Map<String, dynamic> json) {
    return ProviderLocation(
      providerName: json['provider_name'] as String? ?? 'ServeEasy Provider',
      address: json['address'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'provider_name': providerName,
    'address': address,
    'lat': lat,
    'lng': lng,
  };

  @override
  List<Object?> get props => [providerName, address, lat, lng];
}

/// Service catalog item returned by `/services` and `/services/{id}`.
class ServiceModel extends Equatable {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.durationMinutes,
    required this.isActive,
    required this.location,
    this.imageUrl,
    this.rating = 4.8,
    this.distanceKm,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final ProviderLocation location;
  final String? imageUrl;
  final double rating;
  final double? distanceKm;

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final locationJson =
        json['location'] as Map<String, dynamic>? ??
        <String, dynamic>{
          'provider_name': json['provider_name'] ?? 'ServeEasy Provider',
          'address': json['address'] ?? '',
          'lat': json['lat'] ?? 0.0,
          'lng': json['lng'] ?? 0.0,
        };
    return ServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 60,
      isActive: json['is_active'] as bool? ?? true,
      location: ProviderLocation.fromJson(locationJson),
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'price': price,
    'duration_minutes': durationMinutes,
    'is_active': isActive,
    'location': location.toJson(),
    'image_url': imageUrl,
    'rating': rating,
    'distance_km': distanceKm,
  };

  ServiceModel copyWith({double? distanceKm}) {
    return ServiceModel(
      id: id,
      name: name,
      description: description,
      category: category,
      price: price,
      durationMinutes: durationMinutes,
      isActive: isActive,
      location: location,
      imageUrl: imageUrl,
      rating: rating,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    category,
    price,
    durationMinutes,
    isActive,
    location,
    imageUrl,
    rating,
    distanceKm,
  ];
}
