import 'app_environment.dart';

/// Application environment configuration controlled via `--dart-define`
/// or `--dart-define-from-file=env/<env>.json`.
///
/// Examples:
/// ```
/// flutter run --dart-define=ENV=dev
/// flutter run --dart-define=ENV=stage
/// flutter run --dart-define=ENV=prod
/// flutter run --dart-define-from-file=env/prod.json
/// ```
class AppConfig {
  const AppConfig._();

  static const String _envRaw = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  static const String _useMockApiRaw = String.fromEnvironment('USE_MOCK_API');
  static const String _apiBaseUrlRaw = String.fromEnvironment('API_BASE_URL');
  static const String _wsBaseUrlRaw = String.fromEnvironment('WS_BASE_URL');

  static AppEnvironment get environment => AppEnvironment.fromString(_envRaw);

  /// Whether to use the in-app mock API and mock WebSocket layer.
  static bool get useMockApi {
    if (_useMockApiRaw.isNotEmpty) {
      return _useMockApiRaw.toLowerCase() == 'true';
    }
    return environment.defaultUseMockApi;
  }

  /// Base URL for the REST API when [useMockApi] is false.
  static String get apiBaseUrl => _apiBaseUrlRaw.isNotEmpty
      ? _apiBaseUrlRaw
      : environment.defaultApiBaseUrl;

  /// WebSocket URL for live booking status updates when [useMockApi] is false.
  static String get wsBaseUrl =>
      _wsBaseUrlRaw.isNotEmpty ? _wsBaseUrlRaw : environment.defaultWsBaseUrl;

  /// Custom URL scheme for deep links.
  static const String deepLinkScheme = 'serveeasy';
}
