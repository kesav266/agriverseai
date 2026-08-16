import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Environment { development, staging, production }

class EnvConfig {
  EnvConfig._();

  static const String defaultEnvFile = '.env.dev';
  static const String _envFileFromDefine = String.fromEnvironment('ENV_FILE');
  static const String _environmentFromDefine = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static String activeEnvFile = defaultEnvFile;
  static String apiBaseUrl = '';
  static Environment environment = Environment.development;
  static bool enableMock = true;
  static int cacheTtlSeconds = 300;
  static String firebaseProject = '';
  static String sentryDsn = '';
  static String logLevel = 'info';

  static Future<void> init([String? envFile]) async {
    final resolvedEnvFile = envFile ?? resolveEnvFile();
    await dotenv.load(fileName: resolvedEnvFile);

    activeEnvFile = resolvedEnvFile;
    apiBaseUrl = _get('API_BASE_URL');
    environment = _parseEnvironment(_get('ENV'));
    enableMock = _parseBool(_get('ENABLE_MOCK', fallback: 'true'));
    cacheTtlSeconds = int.parse(_get('CACHE_TTL_SECONDS', fallback: '300'));
    firebaseProject = _get('FIREBASE_PROJECT');
    sentryDsn = _get('SENTRY_DSN', fallback: '');
    logLevel = _get('LOG_LEVEL', fallback: 'info');
  }

  static String resolveEnvFile({String? envFile, String? environmentName}) {
    final explicitEnvFile = (envFile ?? _envFileFromDefine).trim();
    if (explicitEnvFile.isNotEmpty) {
      return explicitEnvFile;
    }

    return envFileFor(environmentName ?? _environmentFromDefine);
  }

  static String envFileFor(String environmentName) {
    return switch (environmentName.trim().toLowerCase()) {
      'production' || 'prod' => '.env.prod',
      'staging' || 'stage' => '.env.staging',
      'development' || 'dev' => '.env.dev',
      _ => defaultEnvFile,
    };
  }

  static bool get isDevelopment => environment == Environment.development;
  static bool get isStaging => environment == Environment.staging;
  static bool get isProduction => environment == Environment.production;
  static bool get useMockServices => enableMock;
  static bool get useRealServices => !enableMock;

  static String _get(String key, {String? fallback}) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      if (fallback != null) {
        return fallback;
      }
      throw Exception('Missing required environment variable: $key');
    }
    return value;
  }

  static Environment _parseEnvironment(String value) {
    return switch (value) {
      'development' => Environment.development,
      'staging' => Environment.staging,
      'production' => Environment.production,
      _ => Environment.development,
    };
  }

  static bool _parseBool(String value) {
    return switch (value.trim().toLowerCase()) {
      'true' || '1' || 'yes' || 'y' => true,
      'false' || '0' || 'no' || 'n' => false,
      _ => true,
    };
  }
}
