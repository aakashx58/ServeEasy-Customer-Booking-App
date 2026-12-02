import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/service_model.dart';
import '../../theme/app_typography.dart';

/// Embeds the native Swift MapKit `UiKitView` on iOS and handles pin-tap callbacks.
class NativeNearbyMap extends StatefulWidget {
  const NativeNearbyMap({
    super.key,
    required this.services,
    required this.centerLat,
    required this.centerLng,
    required this.onProviderTapped,
  });

  final List<ServiceModel> services;
  final double centerLat;
  final double centerLng;
  final ValueChanged<String> onProviderTapped;

  @override
  State<NativeNearbyMap> createState() => _NativeNearbyMapState();
}

class _NativeNearbyMapState extends State<NativeNearbyMap> {
  MethodChannel? _channel;

  @override
  void didUpdateWidget(covariant NativeNearbyMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_channel != null &&
        (oldWidget.services != widget.services ||
            oldWidget.centerLat != widget.centerLat ||
            oldWidget.centerLng != widget.centerLng)) {
      _channel!.invokeMethod<void>('updateProviders', _creationParams());
    }
  }

  Map<String, dynamic> _creationParams() => {
        'centerLat': widget.centerLat,
        'centerLng': widget.centerLng,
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

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      // Fallback preview when running on non-iOS host or widget tests.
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
                  'Native MapKit View (${widget.services.length} providers)',
                  style: AppTypography.titleMedium(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.services
                      .map((s) => ActionChip(
                            label: Text(s.location.providerName),
                            onPressed: () => widget.onProviderTapped(s.id),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      );
    }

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
}
