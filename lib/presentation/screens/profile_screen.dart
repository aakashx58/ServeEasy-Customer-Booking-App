import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_label.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/auth/auth_event.dart';
import '../../features/auth/auth_state.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/bookings/bookings_state.dart';
import '../../features/theme/theme_cubit.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.profile)),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final user =
              authState is AuthAuthenticated ? authState.user : null;
          final initial = (user?.name.isNotEmpty ?? false)
              ? user!.name[0].toUpperCase()
              : 'S';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primaryContainer,
                      theme.colorScheme.surfaceContainerHighest,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        initial,
                        style: AppTypography.sectionTitle(context).copyWith(
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? AppLabel.guest,
                            style: AppTypography.sectionTitle(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '',
                            style: AppTypography.bodyMedium(context).copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.success.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                            ),
                            child: Text(
                              AppLabel.verifiedCustomer,
                              style: AppTypography.labelSmall(context).copyWith(
                                color: colors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Live Booking Stats Row
              BlocBuilder<BookingsBloc, BookingsState>(
                builder: (context, bookingState) {
                  return Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: AppLabel.upcoming,
                          value: '${bookingState.upcoming.length}',
                          icon: Icons.upcoming_outlined,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          label: AppLabel.completed,
                          value: '${bookingState.completed.length}',
                          icon: Icons.check_circle_outline,
                          color: colors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          label: AppLabel.totalBookings,
                          value: '${bookingState.bookings.length}',
                          icon: Icons.receipt_long_outlined,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // Environment & Security Section
              Text(
                AppLabel.securityAndEnv,
                style: AppTypography.labelLarge(context).copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.cloud_outlined,
                      iconColor: theme.colorScheme.primary,
                      title: AppLabel.apiEnvironment,
                      subtitle:
                          '${AppConfig.environment.name.toUpperCase()} • '
                          '${AppConfig.useMockApi ? AppLabel.mockApiLabel : AppConfig.apiBaseUrl}',
                    ),
                    const Divider(height: 1),
                    _ProfileTile(
                      icon: Icons.security_outlined,
                      iconColor: colors.success,
                      title: AppLabel.tokenStorage,
                      subtitle: AppLabel.keychainSubtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // App Info Section
              Text(
                AppLabel.preferences,
                style: AppTypography.labelLarge(context).copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusSm,
                                  ),
                                ),
                                child: Icon(
                                  Icons.dark_mode_outlined,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                AppLabel.appearance,
                                style: AppTypography.cardTitle(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          BlocBuilder<ThemeCubit, ThemeMode>(
                            builder: (context, mode) {
                              return SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<ThemeMode>(
                                  segments: const [
                                    ButtonSegment(
                                      value: ThemeMode.system,
                                      label: Text(AppLabel.themeSystem),
                                    ),
                                    ButtonSegment(
                                      value: ThemeMode.light,
                                      label: Text(AppLabel.themeLight),
                                    ),
                                    ButtonSegment(
                                      value: ThemeMode.dark,
                                      label: Text(AppLabel.themeDark),
                                    ),
                                  ],
                                  selected: {mode},
                                  onSelectionChanged: (selection) {
                                    context
                                        .read<ThemeCubit>()
                                        .setThemeMode(selection.first);
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    _ProfileTile(
                      icon: Icons.notifications_active_outlined,
                      iconColor: theme.colorScheme.secondary,
                      title: AppLabel.pushNotifications,
                      subtitle: AppLabel.pushNotificationsSubtitle,
                    ),
                    const Divider(height: 1),
                    _ProfileTile(
                      icon: Icons.info_outline,
                      iconColor: theme.colorScheme.onSurfaceVariant,
                      title: AppLabel.appVersion,
                      subtitle: '1.0.0',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logout CTA
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<BookingsBloc>().add(
                          const ClearBookingsRequested(),
                        );
                    context.read<AuthBloc>().add(const LogoutRequested());
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(AppLabel.logOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: AppTypography.titleMedium(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.labelSmall(context).copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.cardTitle(context),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall(context),
      ),
    );
  }
}
