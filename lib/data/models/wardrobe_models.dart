import 'dart:typed_data';
import '../../data/models/recommendation_model.dart';
import '../../data/models/scan_response_model.dart';

/// Model untuk menyimpan satu histori scan outfit
class OutfitHistory {
  final String id;
  final DateTime scannedAt;
  final String clothingType;    // 'Atasan', 'Bawahan'
  final String detectedColor;   // nama warna, misal 'Navy Blue'
  final String detectedHex;     // kode hex, misal '#1A365D'
  final String harmonyType;     // 'Analogous', 'Complementary', dll.
  final String? previewImageUrl; // URL foto dari server Laravel
  final Uint8List? localImageBytes; // gambar hasil scan (web-compatible)
  final ScanResponseModel result;

  const OutfitHistory({
    required this.id,
    required this.scannedAt,
    required this.clothingType,
    required this.detectedColor,
    required this.detectedHex,
    this.harmonyType = '',
    this.previewImageUrl,
    this.localImageBytes,
    required this.result,
  });

  factory OutfitHistory.fromJson(Map<String, dynamic> json) {
    final scanJson = (json['scan_result'] as Map<String, dynamic>?) ?? {};
    final parsedResult = ScanResponseModel.fromJson(scanJson);
    return OutfitHistory(
      id: (json['id'] ?? '').toString(),
      scannedAt: DateTime.tryParse(json['scanned_at']?.toString() ?? '') ??
          DateTime.now(),
      clothingType: json['clothing_type']?.toString() ?? 'Atasan',
      detectedColor: json['detected_color']?.toString() ??
          parsedResult.detectedShirt.colorName,
      detectedHex: json['detected_hex']?.toString() ??
          parsedResult.detectedShirt.hexCode,
      harmonyType: json['harmony_type']?.toString() ?? '',
      previewImageUrl: json['preview_image_url']?.toString() ??
          parsedResult.detectedShirt.previewImageUrl,
      result: parsedResult,
    );
  }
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

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    final recJson = (json['recommendation'] as Map<String, dynamic>?) ?? {};
    final rec = RecommendationModel.fromJson(recJson);
    return FavoriteItem(
      id: (json['id'] ?? '').toString(),
      productId: json['product_id'] is int
          ? json['product_id']
          : int.tryParse(json['product_id'].toString()) ?? rec.id,
      savedAt: DateTime.tryParse(json['saved_at']?.toString() ?? '') ??
          DateTime.now(),
      clothingType: json['clothing_type']?.toString() ?? 'Atasan',
      detectedColor: json['detected_color']?.toString() ?? '',
      detectedHex: json['detected_hex']?.toString() ?? '#000000',
      recommendation: rec,
    );
  }
}
