import 'package:dio/dio.dart';

import '../../error/exceptions.dart';

/// Maps Dio errors to domain-specific exceptions for the data layer.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _mapException(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
      ),
    );
  }

  Exception _mapException(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return const NetworkException(
        message: 'Connection timed out. Please try again.',
        isTimeout: true,
      );
    }

    if (err.type == DioExceptionType.connectionError) {
      return const NetworkException(
        message: 'No internet connection. Please check your network.',
      );
    }

    final statusCode = err.response?.statusCode;
    final responseData = err.response?.data;
    final message = _extractMessage(responseData) ??
        'An unexpected error occurred';

    if (statusCode == 401) {
      return UnauthorizedException(message: message);
    }

    return ServerException(
      message: message,
      statusCode: statusCode,
      endpoint: err.requestOptions.path,
    );
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String?;
    }
    return null;
  }
}
