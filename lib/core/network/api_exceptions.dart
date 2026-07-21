import 'package:dio/dio.dart';

/// Base exception class for all API-related failures in the application.
abstract class ApiException implements Exception {
  /// User-friendly message explaining the error.
  final String message;

  /// Optional underlying error details or stack trace info.
  final dynamic details;

  /// Constructor
  const ApiException(this.message, [this.details]);

  @override
  String toString() => message;
}

/// Thrown when there is a connection timeout or read/write timeout.
class TimeoutException extends ApiException {
  /// Constructor
  const TimeoutException([String? message, dynamic details])
      : super(message ?? 'Connection timed out. Please try again.', details);
}

/// Thrown when the device has no active internet connection.
class NoInternetException extends ApiException {
  /// Constructor
  const NoInternetException([String? message, dynamic details])
      : super(message ?? 'No internet connection detected. Please check your network settings.', details);
}

/// Thrown when there is an issue with the remote server (e.g. 500 Internal Server Error).
class ServerException extends ApiException {
  /// HTTP status code returned by the server, if any.
  final int? statusCode;

  /// Constructor
  const ServerException({String? message, this.statusCode, dynamic details})
      : super(message ?? 'Server error occurred. Please try again later.', details);
}

/// Thrown when the network request fails due to generic HTTP exceptions or DNS issues.
class NetworkException extends ApiException {
  /// Constructor
  const NetworkException([String? message, dynamic details])
      : super(message ?? 'A network error occurred while communicating with the server.', details);
}

/// Thrown for any unexpected error cases.
class UnknownException extends ApiException {
  /// Constructor
  const UnknownException([String? message, dynamic details])
      : super(message ?? 'An unexpected error occurred. Please try again.', details);
}

/// Helper extension to map Dio exceptions to custom ApiException classes.
extension DioExceptionExtension on DioException {
  /// Converts a [DioException] to the corresponding [ApiException].
  ApiException toApiException() {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(null, this);
      
      case DioExceptionType.badResponse:
        final code = response?.statusCode;
        String? serverMessage;
        
        if (response?.data is Map) {
          final data = response!.data as Map;
          serverMessage = data['error']?.toString() ?? data['message']?.toString();
        }

        // 401 Unauthorized, 403 Forbidden, 429 Too Many Requests, etc.
        if (code == 401 || code == 403) {
          return ServerException(
            message: serverMessage ?? 'Invalid API Key. Please verify your credentials.',
            statusCode: code,
            details: this,
          );
        } else if (code == 429) {
          return ServerException(
            message: serverMessage ?? 'Rate limit exceeded. Please try again later.',
            statusCode: code,
            details: this,
          );
        }
        return ServerException(
          message: serverMessage ?? response?.statusMessage ?? 'Server returned error status code: $code',
          statusCode: code,
          details: this,
        );

      case DioExceptionType.cancel:
        return const UnknownException('Request was cancelled.');
        
      case DioExceptionType.connectionError:
        return const NoInternetException();
        
      case DioExceptionType.badCertificate:
        return NetworkException('Security verification failed.', this);
        
      case DioExceptionType.unknown:
      default:
        // Try to identify DNS / socket lookup issues that might represent No Internet
        if (message != null && (message!.contains('SocketException') || message!.contains('Network is unreachable'))) {
          return const NoInternetException();
        }
        return UnknownException(null, this);
    }
  }
}
