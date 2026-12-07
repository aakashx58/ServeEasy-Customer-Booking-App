import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/cache/local_cache.dart';
import 'core/network/booking_ws_client.dart';
import 'core/network/dio_client.dart';
import 'core/platform/keychain_channel.dart';
import 'core/platform/location_channel.dart';
import 'core/platform/push_channel.dart';
import 'core/router/app_router.dart';
import 'data/models/booking_model.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/booking_repository.dart';
import 'data/repositories/service_repository.dart';
import 'features/auth/auth_bloc.dart';
import 'features/auth/auth_event.dart';
import 'features/auth/auth_state.dart';
import 'features/bookings/bookings_bloc.dart';
import 'features/bookings/bookings_event.dart';
import 'features/connectivity/connectivity_cubit.dart';
import 'features/services/service_bloc.dart';
import 'features/services/service_event.dart';
import 'features/theme/theme_cubit.dart';
import 'theme/app_theme.dart';

class ServeEasyApp extends StatefulWidget {
  const ServeEasyApp({super.key, this._cache});

  final LocalCache? _cache;

  @override
  State<ServeEasyApp> createState() => _ServeEasyAppState();
}

class _ServeEasyAppState extends State<ServeEasyApp> {
  late final LocalCache _cache;
  late final KeychainChannel _keychain;
  late final LocationChannel _locationChannel;
  late final PushChannel _pushChannel;
  late final DioClient _dioClient;
  late final BookingWsClient _wsClient;
  late final AuthRepository _authRepository;
  late final ServiceRepository _serviceRepository;
  late final BookingRepository _bookingRepository;
  late final AuthBloc _authBloc;
  late final ConnectivityCubit _connectivityCubit;
  late final ThemeCubit _themeCubit;
  late final ServiceBloc _serviceBloc;
  late final BookingsBloc _bookingsBloc;
  late final GoRouter _router;

  StreamSubscription<String>? _deepLinkSub;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<BookingStatusEvent>? _wsNotificationSub;
  String? _pendingDeepLinkPath;

  @override
  void initState() {
    super.initState();
    _cache = widget._cache ?? LocalCache();
    _keychain = KeychainChannel();
    _locationChannel = LocationChannel();
    _pushChannel = PushChannel();

    _dioClient = DioClient(
      keychain: _keychain,
      onUnauthorized: () => _authBloc.add(const SessionExpired()),
    );

    _wsClient = BookingWsClient(mockApi: _dioClient.mockApi);
    _authRepository = AuthRepository(
      dio: _dioClient.dio,
      keychain: _keychain,
      cache: _cache,
    );
    _serviceRepository = ServiceRepository(dio: _dioClient.dio, cache: _cache);
    _bookingRepository = BookingRepository(dio: _dioClient.dio, cache: _cache);

    _authBloc = AuthBloc(
      authRepository: _authRepository,
      keychainChannel: _keychain,
      wsClient: _wsClient,
    )..add(const AuthCheckRequested());

    _connectivityCubit = ConnectivityCubit();
    _themeCubit = ThemeCubit(cache: _cache);
    _serviceBloc = ServiceBloc(
      serviceRepository: _serviceRepository,
      locationChannel: _locationChannel,
    );
    _bookingsBloc = BookingsBloc(
      bookingRepository: _bookingRepository,
      wsClient: _wsClient,
    );

    _router = createAppRouter(_authBloc);

    _deepLinkSub = _pushChannel.deepLinks.listen(_handleDeepLink);
    _tokenSub = _pushChannel.deviceTokens.listen(
      _authRepository.registerPushToken,
    );
    _wsNotificationSub = _wsClient.events.listen((event) {
      if (!_cache.readNotificationsEnabled()) return;
      _pushChannel.showNotification(
        title: 'Booking ${event.status.displayLabel}',
        body:
            'Booking #${event.bookingId} is now ${event.status.displayLabel}.',
        bookingId: event.bookingId,
      );
    });
    _pushChannel.checkInitialLaunchPayloads();
  }

  void _handleDeepLink(String rawUrl) {
    final path = parseDeepLinkPath(rawUrl);
    if (path == null) return;
    if (_authBloc.state is AuthAuthenticated) {
      final currentLoc =
          _router.routerDelegate.currentConfiguration.uri.toString();
      if (currentLoc != path) {
        _router.push(path);
      }
    } else {
      _pendingDeepLinkPath = path;
    }
  }

  @override
  void dispose() {
    _deepLinkSub?.cancel();
    _tokenSub?.cancel();
    _wsNotificationSub?.cancel();
    _pushChannel.dispose();
    _wsClient.dispose();
    _dioClient.mockApi?.dispose();
    _authBloc.close();
    _connectivityCubit.close();
    _themeCubit.close();
    _serviceBloc.close();
    _bookingsBloc.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _cache),
        RepositoryProvider.value(value: _dioClient),
        RepositoryProvider.value(value: _serviceRepository),
        RepositoryProvider.value(value: _bookingRepository),
        RepositoryProvider.value(value: _locationChannel),
        RepositoryProvider.value(value: _pushChannel),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider.value(value: _connectivityCubit),
          BlocProvider.value(value: _themeCubit),
          BlocProvider.value(value: _serviceBloc),
          BlocProvider.value(value: _bookingsBloc),
        ],
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              final isOffline = !_connectivityCubit.state.isOnline;
              _serviceBloc.add(LoadServices(isOffline: isOffline));
              _bookingsBloc.add(LoadBookings(isOffline: isOffline));
              if (_pendingDeepLinkPath != null) {
                final target = _pendingDeepLinkPath!;
                _pendingDeepLinkPath = null;
                _router.push(target);
              }
            }
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp.router(
                title: 'ServeEasy',
                theme: lightTheme(),
                darkTheme: darkTheme(),
                themeMode: themeMode,
                routerConfig: _router,
                debugShowCheckedModeBanner: false,
              );
            },
          ),
        ),
      ),
    );
  }
}
