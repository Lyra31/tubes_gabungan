import 'detected_shirt_model.dart';
import 'harmony_target_model.dart';
import 'recommendation_model.dart';

class ScanResponseModel {
  final String status;
  final String message;
  final DetectedShirtModel detectedShirt;
  final String stylingTips;
  final List<HarmonyTargetModel> harmonyTargets;
  final List<RecommendationModel> recommendations;

  const ScanResponseModel({
    required this.status,
    required this.message,
    required this.detectedShirt,
    required this.stylingTips,
    required this.harmonyTargets,
    required this.recommendations,
  });

  factory ScanResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return ScanResponseModel(
      status: json['status'] ?? 'success',
      message: json['message'] ?? '',
      detectedShirt: DetectedShirtModel.fromJson(data['detected_shirt'] ?? {}),
      stylingTips: data['styling_tips'] ?? '',
      harmonyTargets: (data['harmony_targets'] as List<dynamic>?)
              ?.map((item) => HarmonyTargetModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      recommendations: (data['recommendations'] as List<dynamic>?)
              ?.map((item) => RecommendationModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': {
        'detected_shirt': detectedShirt.toJson(),
        'styling_tips': stylingTips,
        'harmony_targets': harmonyTargets.map((e) => e.toJson()).toList(),
        'recommendations': recommendations.map((e) => e.toJson()).toList(),
      },
    };
  }
}
