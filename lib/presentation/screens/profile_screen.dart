import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/cache/local_cache.dart';
import '../../core/constants/app_label.dart';
import '../../core/platform/location_channel.dart';
import '../../core/platform/push_channel.dart';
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
import '../widgets/floating_dock_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver {
  late bool _locationEnabled;
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final cache = context.read<LocalCache?>();
    _locationEnabled = cache?.readLocationEnabled() ?? false;
    _notificationsEnabled = cache?.readNotificationsEnabled() ?? false;
    _syncPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncPermissions();
    }
  }

  Future<void> _syncPermissions() async {
    final cache = context.read<LocalCache?>();
    final locationChannel = context.read<LocationChannel>();
    final pushChannel = context.read<PushChannel>();

    final osLocationGranted = await locationChannel.hasPermission();
    final osPushGranted = await pushChannel.hasPermission();

    final prefLocation = cache?.readLocationEnabled() ?? true;
    final prefPush = cache?.readNotificationsEnabled() ?? true;

    final effectiveLocation = osLocationGranted && prefLocation;
    final effectivePush = osPushGranted && prefPush;

    if (!mounted) return;
    setState(() {
      _locationEnabled = effectiveLocation;
      _notificationsEnabled = effectivePush;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          showCloseIcon: true,
          dismissDirection: DismissDirection.horizontal,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showOpenSettingsDialog({
    required String title,
    required String message,
  }) async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppLabel.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppLabel.openSettings),
          ),
        ],
      ),
    );
    if (openSettings == true && mounted) {
      await context.read<PushChannel>().openAppSettings();
    }
  }

  Future<void> _toggleLocation(bool value) async {
    final cache = context.read<LocalCache?>();
    if (!value) {
      setState(() => _locationEnabled = false);
      await cache?.saveLocationEnabled(false);
      if (!mounted) return;
      _showSnackBar(AppLabel.locationPaused);
      return;
    }

    final sw = Stopwatch()..start();
    try {
      await context.read<LocationChannel>().getCurrentLocation();
      if (!mounted) return;
      setState(() => _locationEnabled = true);
      await cache?.saveLocationEnabled(true);
      _showSnackBar(AppLabel.locationEnabled);
    } catch (_) {
      sw.stop();
      if (!mounted) return;
      setState(() => _locationEnabled = false);
      await cache?.saveLocationEnabled(false);
      // Only show Open Settings dialog if the OS blocked the native prompt immediately.
      if (sw.elapsedMilliseconds < 250) {
        await _showOpenSettingsDialog(
          title: AppLabel.enableLocationTitle,
          message: AppLabel.enableLocationMessage,
        );
      }
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    final cache = context.read<LocalCache?>();
    if (!value) {
      setState(() => _notificationsEnabled = false);
      await cache?.saveNotificationsEnabled(false);
      if (!mounted) return;
      _showSnackBar(AppLabel.notificationsMuted);
      return;
    }

    final pushChannel = context.read<PushChannel>();
    final sw = Stopwatch()..start();
    final granted = await pushChannel.requestPermission();
    sw.stop();
    if (!mounted) return;
    setState(() => _notificationsEnabled = granted);
    await cache?.saveNotificationsEnabled(granted);
    if (granted) {
      _showSnackBar(AppLabel.notificationsEnabled);
    } else if (sw.elapsedMilliseconds < 250) {
      await _showOpenSettingsDialog(
        title: AppLabel.enableNotificationsTitle,
        message: AppLabel.enableNotificationsMessage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.profile)),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated ? authState.user : null;
          final initial = (user?.name.isNotEmpty ?? false)
              ? user!.name[0].toUpperCase()
              : 'S';

          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              FloatingDockNav.bottomClearance(context),
            ),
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

              // App Info, Permissions & Appearance Section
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
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, mode) {
                        return ListTile(
                          leading: _IconBadge(
                            icon: mode == ThemeMode.dark
                                ? Icons.dark_mode_outlined
                                : mode == ThemeMode.light
                                    ? Icons.light_mode_outlined
                                    : Icons.brightness_auto_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(
                            AppLabel.appearance,
                            style: AppTypography.cardTitle(context),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<ThemeMode>(
                                value: mode,
                                isDense: true,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: ThemeMode.system,
                                    child: Text(AppLabel.themeSystem),
                                  ),
                                  DropdownMenuItem(
                                    value: ThemeMode.light,
                                    child: Text(AppLabel.themeLight),
                                  ),
                                  DropdownMenuItem(
                                    value: ThemeMode.dark,
                                    child: Text(AppLabel.themeDark),
                                  ),
                                ],
                                onChanged: (selected) {
                                  if (selected != null) {
                                    context
                                        .read<ThemeCubit>()
                                        .setThemeMode(selected);
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: _IconBadge(
                        icon: Icons.location_on_outlined,
                        color: theme.colorScheme.secondary,
                      ),
                      title: Text(
                        AppLabel.locationAccess,
                        style: AppTypography.cardTitle(context),
                      ),
                      subtitle: Text(
                        AppLabel.locationAccessSubtitle,
                        style: AppTypography.bodySmall(context),
                      ),
                      value: _locationEnabled,
                      onChanged: _toggleLocation,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: _IconBadge(
                        icon: Icons.notifications_active_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        AppLabel.pushNotifications,
                        style: AppTypography.cardTitle(context),
                      ),
                      subtitle: Text(
                        AppLabel.pushNotificationsSubtitle,
                        style: AppTypography.bodySmall(context),
                      ),
                      value: _notificationsEnabled,
                      onChanged: _toggleNotifications,
                    ),
                    const Divider(height: 1),
                    _ProfileTile(
                      icon: Icons.info_outline,
                      iconColor: theme.colorScheme.onSurfaceVariant,
                      title: AppLabel.appVersion,
                      subtitle: AppLabel.appVersionValue,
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

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Icon(icon, color: color, size: 20),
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
      leading: _IconBadge(icon: icon, color: iconColor),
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
