import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../data/models/service_model.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Embeds the native Swift MapKit `UiKitView` on iOS and an OpenStreetMap
/// `FlutterMap` on Android, with unified pin-tap callbacks.
class NativeNearbyMap extends StatefulWidget {
  const NativeNearbyMap({
    super.key,
    required this.services,
    required this.centerLat,
    required this.centerLng,
    required this.onProviderTapped,
    this.selectedServiceId,
  });

  final List<ServiceModel> services;
  final double centerLat;
  final double centerLng;
  final String? selectedServiceId;
  final ValueChanged<String> onProviderTapped;

  @override
  State<NativeNearbyMap> createState() => _NativeNearbyMapState();
}

class _NativeNearbyMapState extends State<NativeNearbyMap> {
  MethodChannel? _channel;
  final MapController _androidMapController = MapController();

  LatLng _initialCenter() {
    if (widget.services.isNotEmpty) {
      final first = widget.services.first;
      return LatLng(first.location.lat, first.location.lng);
    }
    return LatLng(widget.centerLat, widget.centerLng);
  }

  @override
  void didUpdateWidget(covariant NativeNearbyMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_channel != null &&
        (oldWidget.services != widget.services ||
            oldWidget.centerLat != widget.centerLat ||
            oldWidget.centerLng != widget.centerLng)) {
      _channel!.invokeMethod<void>('updateProviders', _creationParams());
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      if (oldWidget.selectedServiceId != widget.selectedServiceId &&
          widget.selectedServiceId != null) {
        final selected = widget.services
            .where((s) => s.id == widget.selectedServiceId)
            .firstOrNull;
        if (selected != null) {
          _androidMapController.move(
            LatLng(selected.location.lat, selected.location.lng),
            14.5,
          );
          return;
        }
      }

      if (oldWidget.centerLat != widget.centerLat ||
          oldWidget.centerLng != widget.centerLng) {
        _androidMapController.move(
          LatLng(widget.centerLat, widget.centerLng),
          13.5,
        );
      }
    }
  }

  @override
  void dispose() {
    _androidMapController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _creationParams() {
    final center = _initialCenter();
    return {
      'centerLat': center.latitude,
      'centerLng': center.longitude,
      'providers': widget.services
          .map((s) => {
                'id': s.id,
                'title': s.location.providerName,
                'subtitle': '${s.name} • \$${s.price.toStringAsFixed(0)}',
                'lat': s.location.lat,
                'lng': s.location.lng,
              })
          .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return UiKitView(
        viewType: 'com.serveeasy/nearby_map',
        creationParams: _creationParams(),
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (viewId) {
          _channel = MethodChannel('com.serveeasy/nearby_map_$viewId');
          _channel!.setMethodCallHandler((call) async {
            if (call.method == 'onPinTapped') {
              final args = Map<String, dynamic>.from(call.arguments as Map);
              final serviceId = args['serviceId'] as String?;
              if (serviceId != null) {
                widget.onProviderTapped(serviceId);
              }
            }
          });
        },
      );
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final theme = Theme.of(context);
      return FlutterMap(
        mapController: _androidMapController,
        options: MapOptions(
          initialCenter: _initialCenter(),
          initialZoom: 13.5,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.customer_booking_app',
          ),
          MarkerLayer(
            markers: [
              // User location dot
              Marker(
                point: LatLng(widget.centerLat, widget.centerLng),
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.surface,
                      width: 3,
                    ),
                  ),
                ),
              ),
              // Labeled service provider pins
              ...widget.services.map((service) {
                final isSelected = service.id == widget.selectedServiceId;
                return Marker(
                  point: LatLng(service.location.lat, service.location.lng),
                  width: 140,
                  height: 62,
                  alignment: Alignment.topCenter,
                  child: Semantics(
                    label: service.location.providerName,
                    button: true,
                    child: GestureDetector(
                      onTap: () => widget.onProviderTapped(service.id),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                              border: Border.all(
                                color: theme.colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '\$${service.price.toStringAsFixed(0)} • ${service.location.providerName}',
                              style: AppTypography.labelSmall(context).copyWith(
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.location_on_rounded,
                            size: isSelected ? 34 : 28,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      );
    }

    // Fallback preview for headless widget tests / desktop.
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, size: 48),
              const SizedBox(height: 12),
              Text(
                'Nearby Map (${widget.services.length} providers)',
                style: AppTypography.titleMedium(context),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.services
                    .map(
                      (s) => ActionChip(
                        label: Text(s.location.providerName),
                        onPressed: () => widget.onProviderTapped(s.id),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
