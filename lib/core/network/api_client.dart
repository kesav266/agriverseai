import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import '../config/app_config.dart';
import '../config/env_config.dart';
import '../logging/app_logger.dart';
import '../services/secure_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final logger = ref.watch(loggerProvider);
  final storage = ref.watch(secureStorageProvider);
  return ApiClient.create(logger: logger, storage: storage);
});

class ApiClient {
  ApiClient._();

  static Dio create({
    required AppLogger logger,
    required FlutterSecureStorage storage,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: AppConfig.connectionTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(storage: storage, dio: dio),
      RetryInterceptor(dio: dio),
      ErrorInterceptor(),
      if (!EnvConfig.isProduction)
        TalkerDioLogger(
          talker: logger.talker,
          settings: const TalkerDioLoggerSettings(
            printRequestHeaders: false,
            printResponseHeaders: false,
            printRequestData: true,
            printResponseData: true,
          ),
        ),
    ]);

    return dio;
  }
}
