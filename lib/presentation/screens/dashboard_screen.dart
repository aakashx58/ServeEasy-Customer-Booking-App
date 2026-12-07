import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../core/platform/push_channel.dart';
import '../../data/models/service_model.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/auth/auth_state.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_event.dart';
import '../../features/services/service_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../widgets/floating_dock_nav.dart';
import '../widgets/state_views.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onSeeAllServices,
    this.onOpenNearby,
  });

  final VoidCallback? onSeeAllServices;
  final VoidCallback? onOpenNearby;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _carouselController =
      PageController(viewportFraction: 0.9);
  int _carouselIndex = 0;
  static bool _hasRequestedNotificationPermission = false;

  @override
  void initState() {
    super.initState();
    if (!_hasRequestedNotificationPermission) {
      _hasRequestedNotificationPermission = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<PushChannel>().requestPermission();
        }
      });
    }
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;
    final authState = context.watch<AuthBloc>().state;
    final userName =
        authState is AuthAuthenticated ? authState.user.name : AppLabel.guest;
    final upcomingCount =
        context.watch<BookingsBloc>().state.upcoming.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Hi, $userName',
          style: AppTypography.titleMedium(context)
              .copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          Semantics(
            label: AppLabel.notifications,
            button: true,
            child: IconButton(
              tooltip: AppLabel.notifications,
              onPressed: () => context.push('/notifications'),
              icon: Badge(
                isLabelVisible: upcomingCount > 0,
                label: Text('$upcomingCount'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<ServiceBloc, ServiceState>(
        builder: (context, state) {
          if (state.status == ServiceStatus.loading) {
            return const LoadingShimmerList();
          }
          if (state.status == ServiceStatus.error) {
            return ErrorStateView(
              message: state.errorMessage ?? AppLabel.unableToLoadServices,
              onRetry: () => context
                  .read<ServiceBloc>()
                  .add(LoadServices(isOffline: isOffline)),
            );
          }

          final activeServices =
              state.services.where((s) => s.isActive).toList();
          if (activeServices.isEmpty) {
            return const EmptyStateView(
              icon: Icons.home_repair_service_outlined,
              title: AppLabel.noServicesFound,
              subtitle: AppLabel.noServicesSubtitle,
            );
          }

          final featured = activeServices.take(3).toList();
          final featuredProviders = activeServices.take(5).toList();
          final popular = (activeServices.toList()
                ..sort((a, b) => b.rating.compareTo(a.rating)))
              .take(5)
              .toList();

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ServiceBloc>().add(
                    LoadServices(isOffline: isOffline, refresh: true),
                  );
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                0,
                12,
                0,
                FloatingDockNav.bottomClearance(context),
              ),
              children: [
                // Featured Carousel
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    AppLabel.featuredOffers,
                    style: AppTypography.sectionTitle(context),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 186,
                  child: PageView.builder(
                    controller: _carouselController,
                    itemCount: featured.length,
                    onPageChanged: (i) => setState(() => _carouselIndex = i),
                    itemBuilder: (context, index) {
                      final service = featured[index];
                      return _FeaturedCarouselCard(
                        service: service,
                        onTap: () => context.push(
                          '/services/${service.id}',
                          extra: service,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(featured.length, (i) {
                    final active = i == _carouselIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusFull),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),

                // Popular Services Horizontal List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppLabel.popularServices,
                          style: AppTypography.sectionTitle(context),
                        ),
                      ),
                      if (widget.onSeeAllServices != null)
                        TextButton(
                          onPressed: widget.onSeeAllServices,
                          child: const Text(AppLabel.seeAll),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: popular.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final service = popular[index];
                      return _PopularServiceCard(
                        service: service,
                        onTap: () => context.push(
                          '/services/${service.id}',
                          extra: service,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Explore Nearby Providers Shortcut Card
                if (widget.onOpenNearby != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Card(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        onTap: widget.onOpenNearby,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.map_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLabel.exploreNearbyTitle,
                                      style: AppTypography.cardTitle(context),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AppLabel.exploreNearbySubtitle,
                                      style: AppTypography.bodySmall(context)
                                          .copyWith(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Featured Providers List (5 on Home + See All)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppLabel.featuredProviders,
                          style: AppTypography.sectionTitle(context),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/providers'),
                        child: const Text(AppLabel.seeAll),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...featuredProviders.map(
                  (service) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          child: service.imageUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: service.imageUrl!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 128,
                                  memCacheHeight: 128,
                                  placeholder: (_, _) => Container(
                                    width: 48,
                                    height: 48,
                                    color: theme.colorScheme.primaryContainer,
                                    child: Icon(
                                      Icons.storefront_outlined,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  errorWidget: (_, _, _) => Container(
                                    width: 48,
                                    height: 48,
                                    color: theme.colorScheme.primaryContainer,
                                    child: Icon(
                                      Icons.storefront_outlined,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 48,
                                  height: 48,
                                  color: theme.colorScheme.primaryContainer,
                                  child: Icon(
                                    Icons.storefront_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                        ),
                        title: Text(
                          service.location.providerName,
                          style: AppTypography.cardTitle(context),
                        ),
                        subtitle: Text(
                          '${service.name} • ★ ${service.rating.toStringAsFixed(1)}',
                          style: AppTypography.bodySmall(context),
                        ),
                        trailing: Text(
                          '\$${service.price.toStringAsFixed(0)}',
                          style: AppTypography.titleSmall(context).copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () => context.push(
                          '/services/${service.id}',
                          extra: service,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FeaturedCarouselCard extends StatelessWidget {
  const _FeaturedCarouselCard({required this.service, required this.onTap});

  final ServiceModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (service.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: service.imageUrl!,
                  fit: BoxFit.cover,
                  memCacheWidth: 800,
                  placeholder: (_, _) => Container(
                    color: theme.colorScheme.primaryContainer,
                  ),
                  errorWidget: (_, _, _) => Container(
                    color: theme.colorScheme.primaryContainer,
                  ),
                )
              else
                Container(color: theme.colorScheme.primaryContainer),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.92),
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
                    Text(
                      service.name,
                      style: AppTypography.sectionTitle(context).copyWith(
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${service.location.providerName} • ${service.durationMinutes} min',
                            style: AppTypography.bodySmall(context).copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: onTap,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          child: Text('\$${service.price.toStringAsFixed(0)}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopularServiceCard extends StatelessWidget {
  const _PopularServiceCard({required this.service, required this.onTap});

  final ServiceModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 172,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (service.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: service.imageUrl!,
                  height: 102,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  memCacheWidth: 360,
                  placeholder: (_, _) => Container(
                    height: 102,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                  errorWidget: (_, _, _) => Container(
                    height: 102,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.handyman_outlined),
                  ),
                )
              else
                Container(
                  height: 102,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Center(child: Icon(Icons.handyman_outlined)),
                ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: AppTypography.cardTitle(context)
                          .copyWith(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.location.providerName,
                      style: AppTypography.bodySmall(context).copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '\$${service.price.toStringAsFixed(0)}',
                          style: AppTypography.titleSmall(context).copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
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
                          style: AppTypography.labelSmall(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
