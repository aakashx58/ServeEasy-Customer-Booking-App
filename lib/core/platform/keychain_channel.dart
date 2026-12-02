import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../utils/app_logger.dart';

/// Typed exception thrown by native iOS platform channels.
class PlatformBridgeException implements Exception {
  const PlatformBridgeException({required this.code, required this.message});

  final String code;
  final String message;

  @override
  String toString() => 'PlatformBridgeException($code): $message';
}

/// Bridge to the native Swift Keychain module (`kSecClassGenericPassword`).
class KeychainChannel {
  KeychainChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.serveeasy/keychain');

  final MethodChannel _channel;
  String? _fallbackToken;

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  Future<void> saveToken(String token) async {
    if (!_isMobile) {
      _fallbackToken = token;
      return;
    }
    try {
      await _channel.invokeMethod<void>('saveToken', {'token': token});
    } on PlatformException catch (e) {
      AppLogger.e('Keychain saveToken failed: ${e.code}');
      throw PlatformBridgeException(
        code: e.code,
        message: e.message ?? 'Failed to save token to Keychain',
      );
    } on MissingPluginException {
      _fallbackToken = token;
    }
  }

  Future<String?> readToken() async {
    if (!_isMobile) {
      return _fallbackToken;
    }
    try {
      return await _channel.invokeMethod<String>('readToken');
    } on PlatformException catch (e) {
      AppLogger.e('Keychain readToken failed: ${e.code}');
      throw PlatformBridgeException(
        code: e.code,
        message: e.message ?? 'Failed to read token from Keychain',
      );
    } on MissingPluginException {
      return _fallbackToken;
    }
  }

  Future<void> deleteToken() async {
    _fallbackToken = null;
    if (!_isMobile) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('deleteToken');
    } on PlatformException catch (e) {
      AppLogger.e('Keychain deleteToken failed: ${e.code}');
      throw PlatformBridgeException(
        code: e.code,
        message: e.message ?? 'Failed to delete token from Keychain',
      );
    } on MissingPluginException {
      _fallbackToken = null;
    }
  }
}
