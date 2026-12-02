import 'package:dio/dio.dart';
import '../../core/cache/local_cache.dart';
import '../../core/network/api_exception.dart';
import '../../core/platform/keychain_channel.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({
    required this._dio,
    required this._keychain,
    required this._cache,
  });

  final Dio _dio;
  final KeychainChannel _keychain;
  final LocalCache _cache;

  Future<UserModel?> restoreSession() async {
    final token = await _keychain.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    return _cache.readUser() ??
        const UserModel(
          id: 'usr-1',
          name: 'Customer',
          email: 'customer@serveeasy.app',
        );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );
      final auth = AuthResponse.fromJson(response.data ?? const {});
      await _keychain.saveToken(auth.accessToken);
      await _cache.saveUser(auth.user);
      return auth;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      final auth = AuthResponse.fromJson(response.data ?? const {});
      await _keychain.saveToken(auth.accessToken);
      await _cache.saveUser(auth.user);
      return auth;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> registerPushToken(String token) async {
    try {
      await _dio.post<void>(
        '/devices',
        data: {'token': token, 'platform': 'ios'},
      );
    } on DioException {
      // Non-fatal; push token registration will retry on next launch.
    }
  }

  Future<void> logout() async {
    await _keychain.deleteToken();
    await _cache.clearAll();
  }
}
