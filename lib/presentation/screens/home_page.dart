import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_label.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_event.dart';
import '../widgets/adaptive_split_layout.dart';
import '../widgets/state_views.dart';
import 'bookings_screen.dart';
import 'dashboard_screen.dart';
import 'nearby_map_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: AppLabel.navHome,
    ),
    NavigationDestination(
      icon: Icon(Icons.home_repair_service_outlined),
      selectedIcon: Icon(Icons.home_repair_service),
      label: AppLabel.navServices,
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: AppLabel.navNearby,
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: AppLabel.navBookings,
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: AppLabel.navProfile,
    ),
  ];

  Widget _currentBody() {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(
          onSeeAllServices: () => setState(() => _selectedIndex = 1),
          onOpenNearby: () => setState(() => _selectedIndex = 2),
        );
      case 1:
        return const ServicesScreen();
      case 2:
        return const NearbyMapScreen();
      case 3:
        return const BookingsScreen();
      case 4:
      default:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state.isOnline;
    final isTablet = AdaptiveSplitLayout.isTablet(context);

    return BlocListener<ConnectivityCubit, ConnectivityState>(
      listenWhen: (prev, curr) => !prev.isOnline && curr.isOnline,
      listener: (context, _) {
        // Automatically refresh services and bookings when connection returns.
        context
            .read<ServiceBloc>()
            .add(const LoadServices(isOffline: false, refresh: true));
        context
            .read<BookingsBloc>()
            .add(const LoadBookings(isOffline: false, refresh: true));
      },
      child: Scaffold(
        body: Column(
          children: [
            if (!isOnline) const SafeArea(bottom: false, child: OfflineBanner()),
            Expanded(
              child: isTablet
                  ? Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: (i) =>
                              setState(() => _selectedIndex = i),
                          labelType: NavigationRailLabelType.all,
                          destinations: const [
                            NavigationRailDestination(
                              icon: Icon(Icons.home_outlined),
                              selectedIcon: Icon(Icons.home),
                              label: Text(AppLabel.navHome),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.home_repair_service_outlined),
                              selectedIcon: Icon(Icons.home_repair_service),
                              label: Text(AppLabel.navServices),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.map_outlined),
                              selectedIcon: Icon(Icons.map),
                              label: Text(AppLabel.navNearby),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.calendar_month_outlined),
                              selectedIcon: Icon(Icons.calendar_month),
                              label: Text(AppLabel.navBookings),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.person_outline),
                              selectedIcon: Icon(Icons.person),
                              label: Text(AppLabel.navProfile),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: _currentBody()),
                      ],
                    )
                  : _currentBody(),
            ),
          ],
        ),
        bottomNavigationBar: isTablet
            ? null
            : NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) =>
                    setState(() => _selectedIndex = i),
                destinations: _destinations,
              ),
      ),
    );
  }
}
