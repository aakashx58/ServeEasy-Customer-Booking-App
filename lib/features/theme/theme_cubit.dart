import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import '../../core/cache/local_cache.dart';

/// Manages the active [ThemeMode] (System, Light, or Dark) with local persistence.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required LocalCache cache})
      : _cache = cache,
        super(cache.readThemeMode());

  final LocalCache _cache;

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _cache.saveThemeMode(mode);
  }
}
