import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talker/talker.dart';

import '../config/env_config.dart';

final loggerProvider = Provider<AppLogger>((ref) {
  return AppLogger();
});

class AppLogger {
  late final Talker _talker;

  AppLogger() {
    _talker = Talker(
      settings: TalkerSettings(
        useConsoleLogs: !EnvConfig.isProduction,
        enabled: true,
      ),
    );
  }

  Talker get talker => _talker;

  void verbose(String message, [Object? data]) {
    _talker.verbose('$message${data != null ? ' | $data' : ''}');
  }

  void debug(String message, [Object? data]) {
    _talker.debug('$message${data != null ? ' | $data' : ''}');
  }

  void info(String message, [Object? data]) {
    _talker.info('$message${data != null ? ' | $data' : ''}');
  }

  void warning(String message, [Object? data]) {
    _talker.warning('$message${data != null ? ' | $data' : ''}');
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _talker.error(message, error, stackTrace);
  }

  void critical(String message, [Object? error, StackTrace? stackTrace]) {
    _talker.critical(message, error, stackTrace);
  }
}

/// Riverpod observer that logs provider lifecycle events
class RiverpodLogObserver extends ProviderObserver {
  final Talker _talker;

  RiverpodLogObserver(this._talker);

  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    if (!kReleaseMode) {
      _talker.verbose('Provider created: ${provider.name ?? provider.runtimeType}');
    }
  }

  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    if (!kReleaseMode) {
      _talker.verbose('Provider disposed: ${provider.name ?? provider.runtimeType}');
    }
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    _talker.error(
      'Provider error: ${provider.name ?? provider.runtimeType}',
      error,
      stackTrace,
    );
  }
}
