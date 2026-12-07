import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/service_model.dart';
import '../../data/models/user_model.dart';

/// Local offline cache for services, bookings, and non-sensitive user profile.
/// JWT tokens are NEVER stored here (always in iOS Keychain).
class LocalCache {
  static const String _boxName = 'serveeasy_cache';
  static const String _servicesKey = 'cached_services';
  static const String _bookingsKey = 'cached_bookings';
  static const String _userKey = 'cached_user';
  static const String _themeModeKey = 'theme_mode';
  static const String _locationEnabledKey = 'location_enabled';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  Box<dynamic>? _box;

  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  /// Test-only initialization using an already-opened box or custom path.
  Future<void> initWithPath(String path) async {
    Hive.init(path);
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  Future<void> saveUser(UserModel user) async {
    await _box?.put(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? readUser() {
    final raw = _box?.get(_userKey) as String?;
    if (raw == null || raw.isEmpty) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveServices(List<ServiceModel> services) async {
    final encoded = jsonEncode(services.map((s) => s.toJson()).toList());
    await _box?.put(_servicesKey, encoded);
  }

  List<ServiceModel> readServices() {
    final raw = _box?.get(_servicesKey) as String?;
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBookings(List<BookingModel> bookings) async {
    final encoded = jsonEncode(bookings.map((b) => b.toJson()).toList());
    await _box?.put(_bookingsKey, encoded);
  }

  List<BookingModel> readBookings() {
    final raw = _box?.get(_bookingsKey) as String?;
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _box?.put(_themeModeKey, mode.name);
  }

  ThemeMode readThemeMode() {
    final raw = _box?.get(_themeModeKey) as String?;
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveLocationEnabled(bool enabled) async {
    await _box?.put(_locationEnabledKey, enabled);
  }

  bool readLocationEnabled() =>
      (_box?.get(_locationEnabledKey) as bool?) ?? true;

  Future<void> saveNotificationsEnabled(bool enabled) async {
    await _box?.put(_notificationsEnabledKey, enabled);
  }

  bool readNotificationsEnabled() =>
      (_box?.get(_notificationsEnabledKey) as bool?) ?? true;

  Future<void> clearAll() async {
    await _box?.clear();
  }
}
