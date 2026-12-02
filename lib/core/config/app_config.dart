/// Application environment configuration controlled via `--dart-define`.
///
/// Example:
/// ```
/// flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://api.serveeasy.app
/// ```
class AppConfig {
  const AppConfig._();

  /// Whether to use the in-app mock API and mock WebSocket layer.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  /// Base URL for the REST API when [useMockApi] is false.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.serveeasy.example.com',
  );

  /// WebSocket URL for live booking status updates when [useMockApi] is false.
  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'wss://api.serveeasy.example.com',
  );

  /// Custom URL scheme for deep links.
  static const String deepLinkScheme = 'serveeasy';
}
