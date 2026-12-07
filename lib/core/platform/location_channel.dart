import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../utils/app_logger.dart';
import 'keychain_channel.dart';

class UserCoordinates {
  const UserCoordinates({required this.lat, required this.lng});
  final double lat;
  final double lng;
}

/// Bridge to native Swift Core Location (`MethodChannel` + `EventChannel`).
class LocationChannel {
  LocationChannel({MethodChannel? methodChannel, EventChannel? eventChannel})
    : _methodChannel =
          methodChannel ?? const MethodChannel('com.serveeasy/location'),
      _eventChannel =
          eventChannel ?? const EventChannel('com.serveeasy/location_stream');

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  // Default fallback coordinates (San Francisco) when running on non-iOS hosts
  // or when iOS Simulator has no custom location configured.
  static const UserCoordinates defaultFallback = UserCoordinates(
    lat: 37.7879,
    lng: -122.4074,
  );

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  Future<bool> hasPermission() async {
    if (!_isMobile) return true;
    try {
      final granted = await _methodChannel.invokeMethod<bool>('hasPermission');
      return granted ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<UserCoordinates> getCurrentLocation() async {
    if (!_isMobile) {
      return defaultFallback;
    }
    try {
      final result = await _methodChannel.invokeMapMethod<String, dynamic>(
        'getCurrentLocation',
      );
      if (result == null) {
        throw const PlatformBridgeException(
          code: 'LOCATION_UNAVAILABLE',
          message: 'Location returned null.',
        );
      }
      return UserCoordinates(
        lat: (result['lat'] as num).toDouble(),
        lng: (result['lng'] as num).toDouble(),
      );
    } on PlatformException catch (e) {
      AppLogger.w('Location getCurrentLocation failed: ${e.code}');
      throw PlatformBridgeException(
        code: e.code,
        message: e.message ?? 'Unable to fetch location.',
      );
    } on MissingPluginException {
      return defaultFallback;
    }
  }

  Stream<UserCoordinates> locationStream() {
    if (!_isMobile) {
      return Stream.value(defaultFallback);
    }
    return _eventChannel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      return UserCoordinates(
        lat: (map['lat'] as num).toDouble(),
        lng: (map['lng'] as num).toDouble(),
      );
    }).handleError((Object error) {
      if (error is PlatformException) {
        throw PlatformBridgeException(
          code: error.code,
          message: friendlyMessage(error),
        );
      }
      throw error;
    });
  }

  static String friendlyMessage(Object error) {
    final String? code = error is PlatformBridgeException
        ? error.code
        : error is PlatformException
            ? error.code
            : null;
    if (code == 'PERMISSION_DENIED') {
      return 'Location access is turned off. Enable location in Settings to center the map on you.';
    }
    if (code == 'LOCATION_UNAVAILABLE') {
      return 'Unable to detect your current location right now.';
    }
    if (error is PlatformBridgeException) return error.message;
    if (error is PlatformException) {
      return error.message ?? 'Unable to access location.';
    }
    return 'Unable to access location.';
  }
}
