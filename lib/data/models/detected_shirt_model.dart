class DetectedShirtModel {
  final String colorName;
  final String hexCode;
  final List<int> rgb;
  final String? detectedCategory;
  final String? classificationEngine;
  final String? previewImageUrl;
  final String? extractionEngine;

  const DetectedShirtModel({
    required this.colorName,
    required this.hexCode,
    required this.rgb,
    this.detectedCategory,
    this.classificationEngine,
    this.previewImageUrl,
    this.extractionEngine,
  });

  factory DetectedShirtModel.fromJson(Map<String, dynamic> json) {
    return DetectedShirtModel(
      colorName: json['color_name'] ?? 'Unknown',
      hexCode: json['hex_code'] ?? '#000000',
      rgb: (json['rgb'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [0, 0, 0],
      detectedCategory: json['detected_category'],
      classificationEngine: json['classification_engine'],
      previewImageUrl: json['preview_image_url'],
      extractionEngine: json['extraction_engine'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'color_name': colorName,
      'hex_code': hexCode,
      'rgb': rgb,
      'detected_category': detectedCategory,
      'classification_engine': classificationEngine,
      'preview_image_url': previewImageUrl,
      'extraction_engine': extractionEngine,
    };
  }
}
