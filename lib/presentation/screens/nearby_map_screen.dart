import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../core/platform/location_channel.dart';
import '../../core/platform/push_channel.dart';
import '../../data/models/service_model.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../widgets/floating_dock_nav.dart';
import '../widgets/native_nearby_map.dart';

class NearbyMapScreen extends StatefulWidget {
  const NearbyMapScreen({super.key});

  @override
  State<NearbyMapScreen> createState() => _NearbyMapScreenState();
}

class _NearbyMapScreenState extends State<NearbyMapScreen> {
  StreamSubscription<UserCoordinates>? _locationSub;
  final PageController _cardController =
      PageController(viewportFraction: 0.88);
  UserCoordinates _center = LocationChannel.defaultFallback;
  String _selectedCategory = 'All';
  String? _selectedServiceId;
  String? _permissionError;

  static const _categories = [
    'All',
    'Cleaning',
    'Repair',
    'Plumbing',
    'Electrical',
    'Wellness',
  ];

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
          _permissionError = LocationChannel.friendlyMessage(error);
        });
      },
    );
  }

  Future<void> _recenter() async {
    try {
      final coords = await context.read<LocationChannel>().getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _center = coords;
        _permissionError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _permissionError = LocationChannel.friendlyMessage(e));
    }
  }

  @override
  void dispose() {
    // Cancelling the EventChannel subscription stops CLLocationManager on iOS/Android.
    _locationSub?.cancel();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabel.nearbyProviders),
        actions: [
          Semantics(
            label: AppLabel.recenterMap,
            button: true,
            child: IconButton(
              icon: const Icon(Icons.my_location_rounded),
              tooltip: AppLabel.recenterMap,
              onPressed: _recenter,
            ),
          ),
        ],
      ),
      body: BlocBuilder<ServiceBloc, ServiceState>(
        builder: (context, state) {
          final activeServices = state.services.where((s) {
            if (!s.isActive) return false;
            if (_selectedCategory != 'All' &&
                s.category != _selectedCategory) {
              return false;
            }
            return true;
          }).toList();

          return Stack(
            children: [
              NativeNearbyMap(
                services: activeServices,
                centerLat: _center.lat,
                centerLng: _center.lng,
                selectedServiceId: _selectedServiceId ??
                    (activeServices.isNotEmpty ? activeServices.first.id : null),
                onProviderTapped: (serviceId) {
                  final idx =
                      activeServices.indexWhere((s) => s.id == serviceId);
                  if (idx != -1) {
                    setState(() => _selectedServiceId = serviceId);
                    _cardController.animateToPage(
                      idx,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),

              // Floating Category Filter Bar & Count Pill
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final selected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            backgroundColor: theme.colorScheme.surface
                                .withValues(alpha: 0.94),
                            onSelected: (_) {
                              setState(() {
                                _selectedCategory = cat;
                                _selectedServiceId = null;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Material(
                        elevation: 0,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusFull),
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: theme.colorScheme.secondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppLabel.providersNearbyCount(
                                  activeServices.length,
                                ),
                                style: AppTypography.labelMedium(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_permissionError != null)
                Positioned(
                  top: 104,
                  left: 16,
                  right: 16,
                  child: Material(
                    elevation: 0,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    color: theme.colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_off_outlined,
                            size: 18,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _permissionError!,
                              style: AppTypography.bodySmall(context).copyWith(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<PushChannel>().openAppSettings(),
                            child: Text(
                              AppLabel.settings,
                              style: AppTypography.labelMedium(context).copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                            onPressed: () =>
                                setState(() => _permissionError = null),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Bottom Provider Preview Carousel
              if (activeServices.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: FloatingDockNav.bottomClearance(context),
                  height: 136,
                  child: PageView.builder(
                    controller: _cardController,
                    itemCount: activeServices.length,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedServiceId = activeServices[index].id;
                      });
                    },
                    itemBuilder: (context, index) {
                      final service = activeServices[index];
                      final isSelected = _selectedServiceId == service.id ||
                          (_selectedServiceId == null && index == 0);
                      return _NearbyProviderCard(
                        service: service,
                        isSelected: isSelected,
                        onTap: () => context.push(
                          '/services/${service.id}',
                          extra: service,
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NearbyProviderCard extends StatelessWidget {
  const _NearbyProviderCard({
    required this.service,
    required this.isSelected,
    required this.onTap,
  });

  final ServiceModel service;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: isSelected
              ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
              : BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusFull),
                      ),
                      child: Text(
                        service.category,
                        style: AppTypography.labelSmall(context).copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      service.rating.toStringAsFixed(1),
                      style: AppTypography.labelMedium(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  service.name,
                  style: AppTypography.cardTitle(context)
                      .copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        service.location.providerName,
                        style: AppTypography.bodySmall(context).copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '\$${service.price.toStringAsFixed(0)}',
                      style: AppTypography.titleSmall(context).copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.tonal(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(AppLabel.view),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
