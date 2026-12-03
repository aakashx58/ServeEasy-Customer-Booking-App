import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_label.dart';
import '../../features/bookings/bookings_bloc.dart';
import '../../features/bookings/bookings_event.dart';
import '../../features/connectivity/connectivity_cubit.dart';
import '../../features/services/service_bloc.dart';
import '../../features/services/service_event.dart';
import '../widgets/adaptive_split_layout.dart';
import '../widgets/floating_dock_nav.dart';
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

  static const _dockItems = [
    DockNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: AppLabel.navHome,
    ),
    DockNavItem(
      icon: Icons.home_repair_service_outlined,
      selectedIcon: Icons.home_repair_service_rounded,
      label: AppLabel.navServices,
    ),
    DockNavItem(
      icon: Icons.map_outlined,
      selectedIcon: Icons.map_rounded,
      label: AppLabel.navNearby,
    ),
    DockNavItem(
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
      label: AppLabel.navBookings,
    ),
    DockNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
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
        extendBody: !isTablet,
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
                          destinations: _dockItems
                              .map(
                                (item) => NavigationRailDestination(
                                  icon: Icon(item.icon),
                                  selectedIcon: Icon(item.selectedIcon),
                                  label: Text(item.label),
                                ),
                              )
                              .toList(),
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
            : FloatingDockNav(
                selectedIndex: _selectedIndex,
                items: _dockItems,
                onSelected: (i) => setState(() => _selectedIndex = i),
              ),
      ),
    );
  }
}
