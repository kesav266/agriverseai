class AppConfig {
  AppConfig._();

  static const String appName = 'AgriVerse AI';
  static const String appVersion = '1.0.0';

  static const int paginationLimit = 20;
  static const int maxRetryAttempts = 3;
  static const Duration retryInitialDelay = Duration(seconds: 1);
  static const double retryBackoffMultiplier = 2.0;

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const int maxImageSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const int imageQuality = 85;

  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
}
