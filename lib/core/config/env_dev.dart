import 'app_environment.dart';

/// Development environment configuration (uses in-app mock API by default).
class DevEnvironment extends AppEnvironment {
  const DevEnvironment();

  @override
  String get name => 'dev';

  @override
  bool get useMockApi => true;

  @override
  String get apiBaseUrl => 'https://dev-api.serveeasy.example.com';

  @override
  String get wsBaseUrl => 'wss://dev-api.serveeasy.example.com';
}
