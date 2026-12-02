import 'env_dev.dart';
import 'env_prod.dart';
import 'env_stage.dart';

/// Base contract for deployment environment configurations (`dev`, `stage`, `prod`).
abstract class AppEnvironment {
  const AppEnvironment();

  String get name;
  bool get useMockApi;
  String get apiBaseUrl;
  String get wsBaseUrl;

  static AppEnvironment fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'stage':
      case 'staging':
        return const StageEnvironment();
      case 'prod':
      case 'production':
        return const ProdEnvironment();
      case 'dev':
      default:
        return const DevEnvironment();
    }
  }
}
