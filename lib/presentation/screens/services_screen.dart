import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../data/models/service_model.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_event.dart';
import '../../features/services/service_state.dart';
import '../../theme/app_typography.dart';
import '../widgets/adaptive_split_layout.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  ServiceModel? _selectedForTablet;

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
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final isOffline = !context.read<ConnectivityCubit>().state.isOnline;
      context.read<ServiceBloc>().add(LoadMoreServices(isOffline: isOffline));
    }
  }

  void _showPriceFilterDialog(ServiceState state) {
    double maxPrice = state.maxPrice ?? 150;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(AppLabel.filterByMaxPrice),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Up to \$${maxPrice.toStringAsFixed(0)}'),
              Slider(
                min: 40,
                max: 200,
                divisions: 16,
                value: maxPrice,
                onChanged: (v) => setDialogState(() => maxPrice = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.read<ServiceBloc>().add(
                      const FilterServicesChanged(),
                    );
                Navigator.pop(ctx);
              },
              child: const Text(AppLabel.clear),
            ),
            FilledButton(
              onPressed: () {
                context.read<ServiceBloc>().add(
                      FilterServicesChanged(minPrice: 0, maxPrice: maxPrice),
                    );
                Navigator.pop(ctx);
              },
              child: const Text(AppLabel.apply),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabel.servicesTitle),
        actions: [
          BlocBuilder<ServiceBloc, ServiceState>(
            builder: (context, state) {
              return Row(
                children: [
                  Semantics(
                    label: AppLabel.sortByDistance,
                    button: true,
                    child: IconButton(
                      icon: Icon(
                        state.sortByDistance
                            ? Icons.near_me
                            : Icons.near_me_outlined,
                        color: state.sortByDistance
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      tooltip: AppLabel.sortByDistance,
                      onPressed: () => context
                          .read<ServiceBloc>()
                          .add(const ToggleSortByDistance()),
                    ),
                  ),
                  Semantics(
                    label: AppLabel.filterByPrice,
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.tune),
                      tooltip: AppLabel.filterByPrice,
                      onPressed: () => _showPriceFilterDialog(state),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocListener<ServiceBloc, ServiceState>(
        listenWhen: (prev, curr) =>
            prev.locationWarning != curr.locationWarning &&
            curr.locationWarning != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.locationWarning!)),
          );
        },
        child: AdaptiveSplitLayout(
          master: _buildMasterList(isOffline),
          detail: _selectedForTablet != null
              ? ServiceDetailContent(service: _selectedForTablet!)
              : null,
          emptyDetailPlaceholder: const Center(
            child: Text(AppLabel.selectServiceDetails),
          ),
        ),
      ),
    );
  }

  Widget _buildMasterList(bool isOffline) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: AppLabel.searchServicesHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? Semantics(
                      label: AppLabel.clearSearch,
                      button: true,
                      child: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context
                              .read<ServiceBloc>()
                              .add(const SearchServicesChanged(''));
                        },
                      ),
                    )
                  : null,
            ),
            onChanged: (q) =>
                context.read<ServiceBloc>().add(SearchServicesChanged(q)),
          ),
        ),
        BlocBuilder<ServiceBloc, ServiceState>(
          builder: (context, state) {
            return SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: state.category == cat,
                    onSelected: (_) => context.read<ServiceBloc>().add(
                          FilterServicesChanged(
                            category: cat,
                            minPrice: state.minPrice,
                            maxPrice: state.maxPrice,
                          ),
                        ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Expanded(
          child: BlocBuilder<ServiceBloc, ServiceState>(
            builder: (context, state) {
              if (state.status == ServiceStatus.loading) {
                return const LoadingShimmerList();
              }
              if (state.status == ServiceStatus.error) {
                return ErrorStateView(
                  message:
                      state.errorMessage ?? AppLabel.unableToLoadServices,
                  onRetry: () => context
                      .read<ServiceBloc>()
                      .add(LoadServices(isOffline: isOffline)),
                );
              }
              if (state.status == ServiceStatus.empty) {
                return EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: AppLabel.noServicesFound,
                  subtitle: AppLabel.noServicesSubtitle,
                  actionLabel: AppLabel.resetFilters,
                  onAction: () {
                    _searchController.clear();
                    context
                        .read<ServiceBloc>()
                        .add(const SearchServicesChanged(''));
                    context.read<ServiceBloc>().add(
                          const FilterServicesChanged(category: 'All'),
                        );
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<ServiceBloc>().add(
                        LoadServices(isOffline: isOffline, refresh: true),
                      );
                },
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount:
                      state.services.length + (state.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= state.services.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final service = state.services[index];
                    return _ServiceCard(
                      service: service,
                      onTap: () {
                        if (AdaptiveSplitLayout.isTablet(context)) {
                          setState(() => _selectedForTablet = service);
                        } else {
                          context.push(
                            '/services/${service.id}',
                            extra: service,
                          );
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final ServiceModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: service.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: service.imageUrl!,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        memCacheWidth: 256,
                        memCacheHeight: 256,
                        placeholder: (_, _) => Container(
                          width: 84,
                          height: 84,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        errorWidget: (_, _, _) => Container(
                          width: 84,
                          height: 84,
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.handyman_outlined),
                        ),
                      )
                    : Container(
                        width: 84,
                        height: 84,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.handyman_outlined),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            service.name,
                            style: AppTypography.cardTitle(context)
                                .copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!service.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              AppLabel.unavailable,
                              style: AppTypography.labelSmall(context).copyWith(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.location.providerName,
                      style: AppTypography.bodySmall(context).copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '\$${service.price.toStringAsFixed(0)}',
                          style: AppTypography.titleSmall(context).copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '• ${service.durationMinutes} min',
                          style: AppTypography.bodySmall(context),
                        ),
                        const Spacer(),
                        if (service.distanceKm != null)
                          Text(
                            '${service.distanceKm} km',
                            style: AppTypography.labelMedium(context).copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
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
