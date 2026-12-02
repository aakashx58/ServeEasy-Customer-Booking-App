import 'utils/app_logger.dart';

/// Placeholder notification service.
/// Real APNs push and deep links are handled via `PushChannel`.
class NotificationService {
  Function(dynamic)? onMessageReceived;
  Function(dynamic)? onMessageOpenedApp;
  Function(String)? onTokenRefresh;

  Future<void> initialize() async {
    AppLogger.i('Notification service initialized (placeholder)');
  }

  Future<void> showCustomNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    AppLogger.i('Notification: $title - $body');
  }

  Future<void> cancelNotification(int id) async {
    AppLogger.i('Cancel notification: $id');
  }

  Future<void> cancelAllNotifications() async {
    AppLogger.i('Cancel all notifications');
  }

  Future<void> subscribeToTopic(String topic) async {
    AppLogger.i('Subscribe to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    AppLogger.i('Unsubscribe from topic: $topic');
  }

  void dispose() {
    // Cleanup
  }
}

class DeepLinkHandler {
  Future<void> initialize(Function(dynamic) onLinkReceived) async {
    AppLogger.i('Deep link handler initialized (placeholder)');
  }

  void dispose() {
    // Cleanup
  }
}
