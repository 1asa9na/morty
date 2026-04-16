import 'package:dio/dio.dart';

class ApiClient extends Interceptor {
  const ApiClient();

  static const String baseUrl = 'https://rickandmortyapi.com/api';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[Headers.acceptHeader] = Headers.jsonContentType;
    options.headers.putIfAbsent(
      Headers.contentTypeHeader,
      () => Headers.jsonContentType,
    );

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final apiException = _mapException(err);

    handler.next(
      err.copyWith(error: apiException, message: apiException.message),
    );
  }

  ApiException _mapException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Request timed out. Please try again.',
          uri: error.requestOptions.uri,
        );
      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'Secure connection failed.',
          uri: error.requestOptions.uri,
        );
      case DioExceptionType.cancel:
        return ApiException(
          message: 'Request was cancelled.',
          uri: error.requestOptions.uri,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection.',
          uri: error.requestOptions.uri,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          message: _resolveResponseMessage(error),
          statusCode: error.response?.statusCode,
          uri: error.requestOptions.uri,
        );
      case DioExceptionType.unknown:
        return ApiException(
          message: _resolveUnknownMessage(error),
          uri: error.requestOptions.uri,
        );
    }
  }

  String _resolveResponseMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    switch (error.response?.statusCode) {
      case 400:
        return 'Invalid request.';
      case 401:
        return 'Authentication is required.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'Requested resource was not found.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Server is temporarily unavailable.';
      default:
        return 'Request failed. Please try again.';
    }
  }

  String _resolveUnknownMessage(DioException error) {
    final innerError = error.error;
    if (innerError is ApiException) {
      return innerError.message;
    }
    if (innerError is FormatException) {
      return innerError.message;
    }

    return 'Unexpected network error.';
  }
}

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.uri});

  final String message;
  final int? statusCode;
  final Uri? uri;

  @override
  String toString() => message;
}
