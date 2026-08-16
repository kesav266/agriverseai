import 'dart:math';

import 'package:dio/dio.dart';

import '../../config/app_config.dart';

/// Retries failed requests with exponential backoff and jitter.
/// Only retries on network errors and specific server status codes.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = AppConfig.maxRetryAttempts,
    this.initialDelay = AppConfig.retryInitialDelay,
    this.backoffMultiplier = AppConfig.retryBackoffMultiplier,
    this.retryStatusCodes = const {408, 429, 500, 502, 503, 504},
  });

  final Dio dio;
  final int maxRetries;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Set<int> retryStatusCodes;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = _getAttempt(err.requestOptions);

    if (attempt >= maxRetries) {
      return handler.next(err);
    }

    final shouldRetry = _shouldRetry(err);
    if (!shouldRetry) {
      return handler.next(err);
    }

    final delay = _calculateDelay(attempt);
    await Future<void>.delayed(delay);

    try {
      err.requestOptions.extra['retry_attempt'] = attempt + 1;
      final response = await dio.fetch<dynamic>(err.requestOptions);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    if (statusCode != null && retryStatusCodes.contains(statusCode)) {
      return true;
    }

    return false;
  }

  int _getAttempt(RequestOptions options) {
    return options.extra['retry_attempt'] as int? ?? 0;
  }

  Duration _calculateDelay(int attempt) {
    final baseDelay =
        initialDelay.inMilliseconds * pow(backoffMultiplier, attempt).toInt();
    final jitter = Random().nextInt(500);
    return Duration(milliseconds: baseDelay + jitter);
  }
}
