import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../core/platform/location_channel.dart';
import '../../data/models/service_model.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_state.dart';
import '../widgets/native_nearby_map.dart';

class NearbyMapScreen extends StatefulWidget {
  const NearbyMapScreen({super.key});

  @override
  State<NearbyMapScreen> createState() => _NearbyMapScreenState();
}

class _NearbyMapScreenState extends State<NearbyMapScreen> {
  StreamSubscription<UserCoordinates>? _locationSub;
  UserCoordinates _center = LocationChannel.defaultFallback;
  ServiceModel? _selectedService;
  String? _permissionError;

  @override
  void initState() {
    super.initState();
    _startLocationUpdates();
  }

  void _startLocationUpdates() {
    final channel = context.read<LocationChannel>();
    _locationSub = channel.locationStream().listen(
      (coords) {
        if (!mounted) return;
        setState(() {
          _center = coords;
          _permissionError = null;
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _permissionError = error.toString();
        });
      },
    );
  }

  @override
  void dispose() {
    // Cancelling the EventChannel subscription stops CLLocationManager on iOS.
    _locationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.nearbyProviders)),
      body: BlocBuilder<ServiceBloc, ServiceState>(
        builder: (context, state) {
          final activeServices =
              state.services.where((s) => s.isActive).toList();
          return Stack(
            children: [
              NativeNearbyMap(
                services: activeServices,
                centerLat: _center.lat,
                centerLng: _center.lng,
                onProviderTapped: (serviceId) {
                  final found = activeServices
                      .where((s) => s.id == serviceId)
                      .firstOrNull;
                  if (found != null) {
                    setState(() => _selectedService = found);
                  }
                },
              ),
              if (_permissionError != null)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    color: theme.colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _permissionError!,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_selectedService != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Card(
                    child: ListTile(
                      title: Text(_selectedService!.name),
                      subtitle: Text(
                        '${_selectedService!.location.providerName} • \$${_selectedService!.price.toStringAsFixed(0)}',
                      ),
                      trailing: FilledButton(
                        onPressed: () => context.push(
                          '/services/${_selectedService!.id}',
                          extra: _selectedService,
                        ),
                        child: const Text(AppLabel.view),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
