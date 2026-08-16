import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logging/app_logger.dart';

/// Installs global error handlers for uncaught Flutter and platform errors.
class ErrorHandler {
  final AppLogger _logger;

  ErrorHandler(this._logger);

  void initialize() {
    FlutterError.onError = _handleFlutterError;
    PlatformDispatcher.instance.onError = _handlePlatformError;
  }

  void _handleFlutterError(FlutterErrorDetails details) {
    _logger.error(
      'Flutter framework error',
      details.exception,
      details.stack,
    );

    if (kReleaseMode) {
      // In production, report to Crashlytics
      Zone.current.handleUncaughtError(details.exception, details.stack ?? StackTrace.current);
    }
  }

  bool _handlePlatformError(Object error, StackTrace stack) {
    _logger.critical('Unhandled platform error', error, stack);
    return true;
  }
}
