import 'package:dio/dio.dart';
import '../../data/mock/mock_api_interceptor.dart';
import '../config/app_config.dart';
import '../platform/keychain_channel.dart';
import '../utils/app_logger.dart';

/// Configured [Dio] HTTP client with JWT Keychain interceptor, 401 handler,
/// and optional [MockApiInterceptor] controlled by [AppConfig.useMockApi].
class DioClient {
  DioClient({
    required this._keychain,
    required this._onUnauthorized,
    bool? useMockApi,
    MockApiInterceptor? mockInterceptor,
  }) : mockApi = (useMockApi ?? AppConfig.useMockApi)
           ? (mockInterceptor ?? MockApiInterceptor())
           : null {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isPublic = options.path.startsWith('/auth/');
          if (!isPublic) {
            final token = await _keychain.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          AppLogger.d('HTTP ${options.method} ${options.path}');
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            AppLogger.w('HTTP 401 Unauthorized — triggering logout');
            _onUnauthorized();
          }
          handler.next(error);
        },
      ),
    );

    if (mockApi != null) {
      dio.interceptors.add(mockApi!);
    }
  }

  late final Dio dio;
  final KeychainChannel _keychain;
  final void Function() _onUnauthorized;
  final MockApiInterceptor? mockApi;
}
