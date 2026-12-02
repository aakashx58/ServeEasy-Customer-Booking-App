import 'package:dio/dio.dart';

/// Typed exception representing REST API and connectivity failures.
class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;
  bool get isNotFound => statusCode == 404;
  bool get isValidation => statusCode == 400;

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    String message = 'Something went wrong. Please try again.';
    String? code;

    if (data is Map<String, dynamic>) {
      message =
          data['message'] as String? ?? data['error'] as String? ?? message;
      code = data['code'] as String?;
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      message = 'Unable to reach server. Check your internet connection.';
      code = 'NETWORK_ERROR';
    }

    return ApiException(message: message, statusCode: statusCode, code: code);
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
