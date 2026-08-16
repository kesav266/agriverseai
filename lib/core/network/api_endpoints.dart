import '../config/env_config.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => EnvConfig.apiBaseUrl;
  static const String _v1 = '/v1';

  // Auth
  static const String register = '$_v1/auth/register';
  static const String login = '$_v1/auth/login';
  static const String firebaseAuth = '$_v1/auth/firebase';
  static const String verifyOtp = '$_v1/auth/verify-otp';
  static const String refreshToken = '$_v1/auth/refresh';
  static const String logout = '$_v1/auth/logout';
  static const String forgotPassword = '$_v1/auth/forgot-password';

  // Users
  static const String currentUser = '$_v1/users/me';
  static const String updateAvatar = '$_v1/users/me/avatar';
  static const String updateLanguage = '$_v1/users/me/language';

  // Farms
  static const String farms = '$_v1/farms';
  static String farmById(String id) => '$_v1/farms/$id';
  static String farmSoilData(String farmId) => '$_v1/farms/$farmId/soil-data';
  static String farmCrops(String farmId) => '$_v1/farms/$farmId/crops';

  // Crops
  static const String cropRecommend = '$_v1/crops/recommend';
  static const String cropRecommendHistory = '$_v1/crops/recommend/history';
  static const String cropCatalog = '$_v1/crops/catalog';

  // Disease Detection
  static const String diseaseDetect = '$_v1/disease/detect';
  static String diseaseResult(String taskId) => '$_v1/disease/result/$taskId';
  static const String diseaseHistory = '$_v1/disease/history';
  static const String diseaseCatalog = '$_v1/disease/catalog';

  // Weather
  static const String weatherCurrent = '$_v1/weather/current';
  static const String weatherForecast = '$_v1/weather/forecast';
  static const String weatherAlerts = '$_v1/weather/alerts';
  static String weatherFarm(String farmId) => '$_v1/weather/farm/$farmId';

  // Irrigation
  static String irrigationSchedule(String farmId) =>
      '$_v1/irrigation/schedule/$farmId';
  static const String irrigationRecommend = '$_v1/irrigation/recommend';

  // Fertilizer
  static const String fertilizerRecommend = '$_v1/fertilizer/recommend';
  static const String fertilizerHistory = '$_v1/fertilizer/history';

  // Market
  static const String marketPrices = '$_v1/market/prices';
  static String marketPriceByCrop(String cropId) => '$_v1/market/prices/$cropId';
  static const String marketPredict = '$_v1/market/predict';
  static const String marketAlerts = '$_v1/market/alerts';

  // Schemes
  static const String schemes = '$_v1/schemes';
  static const String schemesEligible = '$_v1/schemes/eligible';
  static String schemeById(String id) => '$_v1/schemes/$id';

  // Community
  static const String communityPosts = '$_v1/community/posts';
  static String communityPostById(String id) => '$_v1/community/posts/$id';
  static const String communitySearch = '$_v1/community/search';
  static const String communityAsk = '$_v1/community/ask';

  // Voice
  static const String voiceSession = '$_v1/voice/session';
  static const String voiceMessage = '$_v1/voice/message';
  static const String voiceSessions = '$_v1/voice/sessions';

  // Analytics
  static const String analyticsDashboard = '$_v1/analytics/dashboard';

  // Notifications
  static const String notifications = '$_v1/notifications';
  static const String fcmToken = '$_v1/notifications/fcm-token';
}
