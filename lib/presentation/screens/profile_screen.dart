import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_label.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/auth/auth_event.dart';
import '../../features/auth/auth_state.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../theme/app_typography.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(AppLabel.profile)),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state is AuthAuthenticated ? state.user : null;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          (user?.name.isNotEmpty ?? false)
                              ? user!.name[0].toUpperCase()
                              : 'S',
                          style: AppTypography.sectionTitle(context).copyWith(
                            color: theme.colorScheme.primary,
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
                              style: AppTypography.cardTitle(context),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? '',
                              style: AppTypography.bodyMedium(context).copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_outlined),
                      title: const Text(AppLabel.apiEnvironment),
                      subtitle: Text(
                        '${AppConfig.environment.name.toUpperCase()} • '
                        '${AppConfig.useMockApi ? AppLabel.mockApiLabel : AppConfig.apiBaseUrl}',
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.security_outlined),
                      title: Text(AppLabel.tokenStorage),
                      subtitle: Text(AppLabel.keychainSubtitle),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () {
                  context.read<BookingsBloc>().add(
                        const ClearBookingsRequested(),
                      );
                  context.read<AuthBloc>().add(const LogoutRequested());
                },
                icon: const Icon(Icons.logout),
                label: const Text(AppLabel.logOut),
                style: FilledButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
