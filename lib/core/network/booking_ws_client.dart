import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../data/mock/mock_api_interceptor.dart';
import '../../data/models/booking_model.dart';
import '../config/app_config.dart';
import '../utils/app_logger.dart';

/// WebSocket client for `/ws/bookings` with exponential backoff reconnection.
class BookingWsClient {
  BookingWsClient({this._mockApi, bool? useMockApi})
    : _useMockApi = useMockApi ?? AppConfig.useMockApi;

  final MockApiInterceptor? _mockApi;
  final bool _useMockApi;

  final StreamController<BookingStatusEvent> _controller =
      StreamController<BookingStatusEvent>.broadcast();

  StreamSubscription<dynamic>? _subscription;
  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  int _retryAttempt = 0;
  bool _shouldReconnect = false;
  String? _authToken;

  Stream<BookingStatusEvent> get events => _controller.stream;

  void connect(String? token) {
    _authToken = token;
    _shouldReconnect = true;
    _retryAttempt = 0;
    _openConnection();
  }

  void _openConnection() {
    _subscription?.cancel();
    _channel?.sink.close();

    if (_useMockApi && _mockApi != null) {
      AppLogger.i('Connecting to Mock WebSocket /ws/bookings');
      _subscription = _mockApi.mockWsController.stream.listen(
        (event) {
          _retryAttempt = 0;
          if (!_controller.isClosed) {
            _controller.add(event);
          }
        },
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
      );
      return;
    }

    try {
      final uri = Uri.parse('${AppConfig.wsBaseUrl}/ws/bookings').replace(
        queryParameters: _authToken != null ? {'token': _authToken!} : null,
      );
      AppLogger.i('Connecting to WebSocket /ws/bookings');
      _channel = WebSocketChannel.connect(uri);
      _subscription = _channel!.stream.listen(
        (message) {
          _retryAttempt = 0;
          try {
            final map = jsonDecode(message as String) as Map<String, dynamic>;
            if (!_controller.isClosed) {
              _controller.add(BookingStatusEvent.fromJson(map));
            }
          } catch (e) {
            AppLogger.w('Failed to parse WebSocket message', e);
          }
        },
        onError: (Object err) {
          AppLogger.w('WebSocket error', err);
          _scheduleReconnect();
        },
        onDone: _scheduleReconnect,
      );
    } catch (e) {
      AppLogger.w('WebSocket connection threw', e);
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (!_shouldReconnect || _controller.isClosed) return;
    _reconnectTimer?.cancel();
    final seconds = min(30, pow(2, _retryAttempt).toInt());
    _retryAttempt++;
    AppLogger.i('Scheduling WebSocket reconnect in ${seconds}s');
    _reconnectTimer = Timer(Duration(seconds: seconds), () {
      if (_shouldReconnect) {
        _openConnection();
      }
    });
  }

  void disconnect() {
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
