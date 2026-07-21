import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'api_exceptions.dart';

/// ApiResponse represents a generic wrapper for successful API responses.
class ApiResponse<T> {
  /// Response data payload.
  final T data;

  /// HTTP Status Code.
  final int? statusCode;

  /// Constructor
  const ApiResponse({
    required this.data,
    this.statusCode,
  });
}

/// ApiClient orchestrates network queries using the Dio package.
/// It configures base endpoints, default headers, interceptors, and error recovery.
class ApiClient {
  late final Dio _dio;

  /// Constructor
  ApiClient() {
    _initializeDio();
  }

  void _initializeDio() {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? 'https://api.goldapi.io/api';
    final apiKey = dotenv.env['API_KEY'] ?? '';

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (apiKey.isNotEmpty) 'x-access-token': apiKey,
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('API Request: [${options.method}] ${options.uri}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('API Response: [${response.statusCode}] ${response.requestOptions.uri}');
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          if (kDebugMode) {
            print('API Error: [${error.response?.statusCode}] ${error.requestOptions.uri}');
            print('API Error Message: ${error.message}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Sends a GET request to the specified endpoint.
  ///
  /// Returns an [ApiResponse] containing the parsed data type [T].
  /// Throws an [ApiException] on failure.
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      return ApiResponse<T>(
        data: response.data as T,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw e.toApiException();
    } catch (e) {
      throw UnknownException('Unexpected error occurred during request execution.', e);
    }
  }

  /// Updates headers dynamically (e.g. when setting a new API Key at runtime).
  void updateHeaders(Map<String, String> newHeaders) {
    _dio.options.headers.addAll(newHeaders);
  }
}
