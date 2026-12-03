import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_label.dart';
import '../../data/models/service_model.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../theme/app_typography.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({super.key, required this.service});

  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(service.name)),
      body: ServiceDetailContent(service: service),
    );
  }
}

/// Reusable detail panel used both standalone on iPhone and in iPad split-view.
class ServiceDetailContent extends StatelessWidget {
  const ServiceDetailContent({super.key, required this.service});

  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = context.watch<ConnectivityCubit>().state.isOnline;
    final canBook = service.isActive && isOnline;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: service.imageUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                memCacheWidth: 800,
                placeholder: (context, _) => Container(
                  height: 200,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
                errorWidget: (context, _, _) => Container(
                  height: 200,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Chip(label: Text(service.category)),
              const SizedBox(width: 8),
              if (!service.isActive)
                Chip(
                  label: const Text(AppLabel.unavailable),
                  backgroundColor: theme.colorScheme.errorContainer,
                ),
              const Spacer(),
              Icon(
                Icons.star_rounded,
                color: theme.colorScheme.secondary,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                service.rating.toStringAsFixed(1),
                style: AppTypography.titleSmall(context)
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            service.name,
            style: AppTypography.sectionTitle(context),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${service.price.toStringAsFixed(2)} • ${service.durationMinutes} mins',
            style: AppTypography.titleMedium(context).copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            service.description,
            style: AppTypography.bodyLarge(context),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(service.location.providerName),
              subtitle: Text(service.location.address),
              trailing: service.distanceKm != null
                  ? Text('${service.distanceKm} km')
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canBook
                  ? () => context.push('/book/${service.id}', extra: service)
                  : null,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                !service.isActive
                    ? AppLabel.serviceUnavailable
                    : !isOnline
                        ? AppLabel.offlineBookingDisabled
                        : AppLabel.bookTimeSlot,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
