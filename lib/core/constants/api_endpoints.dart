import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static const String serverHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '192.168.1.101:8000',
  );

  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api/v1';
    return 'http://$serverHost/api/v1';
  }

  static String get baseStorageUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    return 'http://$serverHost';
  }

  // Auth
  static String get register => '${baseUrl.replaceAll('/v1', '')}/register';
  static String get login    => '${baseUrl.replaceAll('/v1', '')}/login';
  static String get profile       => '${baseUrl.replaceAll('/v1', '')}/profile';
  static String get profileAvatar => '${baseUrl.replaceAll('/v1', '')}/profile/avatar';
  static String get logout        => '${baseUrl.replaceAll('/v1', '')}/logout';

  // Core Outfit API
  static String get scanOutfit             => '$baseUrl/scan-outfit';
  static String get previewRecommendations => '$baseUrl/preview-recommendations';
  static String get products               => '$baseUrl/products';
  static String get favorites              => '$baseUrl/favorites';
  static String get histories              => '$baseUrl/histories';
}
