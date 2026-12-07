import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../utils/app_logger.dart';

/// Bridge to native Swift APNs & Deep Link forwarding in `AppDelegate.swift`.
class PushChannel {
  PushChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.serveeasy/push') {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  final MethodChannel _channel;
  final StreamController<String> _deepLinkController =
      StreamController<String>.broadcast();
  final StreamController<String> _tokenController =
      StreamController<String>.broadcast();
  final StreamController<Map<String, dynamic>> _foregroundController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<String> get deepLinks => _deepLinkController.stream;
  Stream<String> get deviceTokens => _tokenController.stream;
  Stream<Map<String, dynamic>> get foregroundNotifications =>
      _foregroundController.stream;

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  Future<bool> hasPermission() async {
    if (!_isMobile) return true;
    try {
      final granted = await _channel.invokeMethod<bool>('hasPermission');
      return granted ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    if (!_isMobile) return true;
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? false;
    } on PlatformException catch (e) {
      AppLogger.w('Push permission request failed: ${e.code}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openAppSettings() async {
    if (!_isMobile) return;
    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } on PlatformException catch (e) {
      AppLogger.w('openAppSettings failed: ${e.code}');
    } on MissingPluginException {
      // Ignored on unsupported hosts
    }
  }

  Future<void> showNotification({
    required String title,
    required String body,
    required String bookingId,
  }) async {
    if (!_isMobile) return;
    try {
      await _channel.invokeMethod<void>('showNotification', {
        'title': title,
        'body': body,
        'booking_id': bookingId,
      });
    } on PlatformException catch (e) {
      AppLogger.w('showNotification failed: ${e.code}');
    } on MissingPluginException {
      // Ignored on unsupported hosts
    }
  }

  Future<void> checkInitialLaunchPayloads() async {
    if (!_isMobile) return;
    try {
      final initialLink = await _channel.invokeMethod<String>(
        'consumeInitialDeepLink',
      );
      if (initialLink != null && initialLink.isNotEmpty) {
        _deepLinkController.add(initialLink);
      }

      final initialPush = await _channel.invokeMapMethod<String, dynamic>(
        'consumeInitialNotification',
      );
      if (initialPush != null) {
        _emitDeepLinkFromPayload(initialPush);
      }
    } on MissingPluginException {
      // Ignored on non-iOS test targets
    }
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onDeviceToken':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        final token = args['token'] as String?;
        if (token != null && token.isNotEmpty) {
          _tokenController.add(token);
        }
        break;
      case 'onDeepLink':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        final url = args['url'] as String?;
        if (url != null && url.isNotEmpty) {
          _deepLinkController.add(url);
        }
        break;
      case 'onNotificationTapped':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        _emitDeepLinkFromPayload(args);
        break;
      case 'onForegroundNotification':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        _foregroundController.add(args);
        break;
    }
  }

  void _emitDeepLinkFromPayload(Map<String, dynamic> payload) {
    final deepLink = payload['deep_link'] as String?;
    if (deepLink != null && deepLink.isNotEmpty) {
      _deepLinkController.add(deepLink);
      return;
    }
    final bookingId = payload['booking_id'] as String?;
    if (bookingId != null && bookingId.isNotEmpty) {
      _deepLinkController.add('serveeasy://bookings/$bookingId');
    }
  }

  void dispose() {
    _deepLinkController.close();
    _tokenController.close();
    _foregroundController.close();
  }
}
