/// Supported deployment environments for ServeEasy.
enum AppEnvironment {
  dev(
    name: 'dev',
    defaultUseMockApi: true,
    defaultApiBaseUrl: 'https://dev-api.serveeasy.example.com',
    defaultWsBaseUrl: 'wss://dev-api.serveeasy.example.com',
  ),
  stage(
    name: 'stage',
    defaultUseMockApi: false,
    defaultApiBaseUrl: 'https://stage-api.serveeasy.example.com',
    defaultWsBaseUrl: 'wss://stage-api.serveeasy.example.com',
  ),
  prod(
    name: 'prod',
    defaultUseMockApi: false,
    defaultApiBaseUrl: 'https://api.serveeasy.example.com',
    defaultWsBaseUrl: 'wss://api.serveeasy.example.com',
  );

  const AppEnvironment({
    required this.name,
    required this.defaultUseMockApi,
    required this.defaultApiBaseUrl,
    required this.defaultWsBaseUrl,
  });

  final String name;
  final bool defaultUseMockApi;
  final String defaultApiBaseUrl;
  final String defaultWsBaseUrl;

  static AppEnvironment fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'stage':
      case 'staging':
        return AppEnvironment.stage;
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'dev':
      default:
        return AppEnvironment.dev;
    }
  }
}
