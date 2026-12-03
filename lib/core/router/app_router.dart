import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/service_model.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/auth/auth_state.dart';
import '../../presentation/screens/booking_detail_screen.dart';
import '../../presentation/screens/create_booking_screen.dart';
import '../../presentation/screens/home_page.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/notifications_screen.dart';
import '../../presentation/screens/providers_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/service_detail_screen.dart';
import '../../presentation/screens/splash_screen.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Parses `serveeasy://bookings/{id}` or `/bookings/{id}` into an app route.
String? parseDeepLinkPath(String rawUrl) {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null) return null;
  if (uri.scheme == 'serveeasy') {
    if (uri.host == 'bookings' && uri.pathSegments.isNotEmpty) {
      return '/bookings/${uri.pathSegments.first}';
    }
    if (uri.path.startsWith('/bookings/')) {
      return uri.path;
    }
  }
  if (rawUrl.startsWith('/bookings/')) return rawUrl;
  return null;
}

GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _GoRouterRefreshStream(authBloc.stream),
    onException: (_, state, router) {
      final path = parseDeepLinkPath(state.uri.toString());
      if (path != null) {
        router.go(path);
      } else {
        router.go('/home');
      }
    },
    redirect: (context, state) {
      final authState = authBloc.state;
      final loc = state.matchedLocation;

      if (authState is AuthInitial || authState is AuthLoading) {
        return loc == '/' ? null : null;
      }

      final isAuthenticated = authState is AuthAuthenticated;
      if (!isAuthenticated) {
        return (loc == '/login' || loc == '/register') ? null : '/login';
      }

      if (state.uri.scheme == 'serveeasy') {
        final deepLinkPath = parseDeepLinkPath(state.uri.toString());
        if (deepLinkPath != null) return deepLinkPath;
      }

      final isAuthRoute = loc == '/login' || loc == '/register' || loc == '/';

      if (isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/services/:id',
        builder: (context, state) {
          final service = state.extra as ServiceModel?;
          if (service == null) {
            return const HomePage();
          }
          return ServiceDetailScreen(service: service);
        },
      ),
      GoRoute(
        path: '/book/:id',
        builder: (context, state) {
          final service = state.extra as ServiceModel?;
          if (service == null) {
            return const HomePage();
          }
          return CreateBookingScreen(service: service);
        },
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return BookingDetailScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/providers',
        builder: (context, state) => const ProvidersScreen(),
      ),
    ],
  );
}
