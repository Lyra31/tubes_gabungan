import 'dart:typed_data';
import '../../data/models/recommendation_model.dart';
import '../../data/models/scan_response_model.dart';

/// Model untuk menyimpan satu histori scan outfit
class OutfitHistory {
  final String id;
  final DateTime scannedAt;
  final String clothingType;    // 'Atasan', 'Bawahan', 'Outfit Lengkap'
  final String detectedColor;   // hex string, misal '#D8C9B9'
  final String detectedHex;
  final String harmonyType;     // 'Analogous', 'Complementary', dll.
  final Uint8List? localImageBytes; // gambar hasil scan (web-compatible)
  final ScanResponseModel result;

  const OutfitHistory({
    required this.id,
    required this.scannedAt,
    required this.clothingType,
    required this.detectedColor,
    required this.detectedHex,
    this.harmonyType = '',
    this.localImageBytes,
    required this.result,
  });
}

/// Model untuk menyimpan satu item favorit
class FavoriteItem {
  final String id;
  final int productId;          // ID produk yang difavoritkan
  final DateTime savedAt;
  final String clothingType;
  final String detectedColor;
  final String detectedHex;
  final RecommendationModel recommendation;

  const FavoriteItem({
    required this.id,
    required this.productId,
    required this.savedAt,
    required this.clothingType,
    required this.detectedColor,
    required this.detectedHex,
    required this.recommendation,
  });
}
