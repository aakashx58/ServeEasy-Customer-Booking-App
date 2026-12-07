import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_event.dart';
import '../../features/services/service_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../widgets/state_views.dart';

class ProvidersScreen extends StatelessWidget {
  const ProvidersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOffline = !context.watch<ConnectivityCubit>().state.isOnline;

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.featuredProviders)),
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

          final providers = state.services.where((s) => s.isActive).toList();
          if (providers.isEmpty) {
            return const EmptyStateView(
              icon: Icons.storefront_outlined,
              title: AppLabel.noServicesFound,
              subtitle: AppLabel.noServicesSubtitle,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: providers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final service = providers[index];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
                    '${service.name} • ★ ${service.rating.toStringAsFixed(1)}\n${service.location.address}',
                    style: AppTypography.bodySmall(context),
                  ),
                  isThreeLine: true,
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
              );
            },
          );
        },
      ),
    );
  }
}
