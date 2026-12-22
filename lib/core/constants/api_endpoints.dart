import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static const String defaultBaseOrigin = String.fromEnvironment(
    'API_ORIGIN',
    defaultValue: 'https://backendoutfitku-production.up.railway.app',
  );

  static String get baseUrl {
    return '$defaultBaseOrigin/api/v1';
  }

  static String get baseStorageUrl {
    return defaultBaseOrigin;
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
