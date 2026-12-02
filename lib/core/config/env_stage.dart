import 'app_environment.dart';

/// Staging environment configuration.
/// Placeholders are replaced during CI/CD builds.
class StageEnvironment extends AppEnvironment {
  const StageEnvironment();

  @override
  String get name => 'stage';

  @override
  bool get useMockApi => false;

  @override
  String get apiBaseUrl => 'https://{{STAGE_API_BASE_URL}}';

  @override
  String get wsBaseUrl => 'wss://{{STAGE_WS_BASE_URL}}';
}
