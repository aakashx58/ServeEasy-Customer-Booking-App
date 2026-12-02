import 'app_environment.dart';

/// Production environment configuration.
/// Placeholders are replaced during CI/CD builds.
class ProdEnvironment extends AppEnvironment {
  const ProdEnvironment();

  @override
  String get name => 'prod';

  @override
  bool get useMockApi => false;

  @override
  String get apiBaseUrl => 'https://{{PROD_API_BASE_URL}}';

  @override
  String get wsBaseUrl => 'wss://{{PROD_WS_BASE_URL}}';
}
