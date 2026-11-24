class RecommendationModel {
  final int id;
  final String name;
  final String subCategory;
  final String articleType;
  final String baseColour;
  final String hexCode;
  final String imageUrl;
  final String? description;
  final String harmonyType;
  final String harmonyLabel;
  final String stylingReason;
  final double deltaE;
  final int matchPercentage;

  const RecommendationModel({
    required this.id,
    required this.name,
    required this.subCategory,
    required this.articleType,
    required this.baseColour,
    required this.hexCode,
    required this.imageUrl,
    this.description,
    required this.harmonyType,
    required this.harmonyLabel,
    required this.stylingReason,
    required this.deltaE,
    required this.matchPercentage,
  });

  factory RecommendationModel.fromJson(Map<String, dynamic> json) {
    return RecommendationModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Pakaian',
      subCategory: json['subCategory'] ?? 'Bottomwear',
      articleType: json['articleType'] ?? 'Pants',
      baseColour: json['baseColour'] ?? '',
      hexCode: json['hex_code'] ?? '#000000',
      imageUrl: json['image_url'] ?? '',
      description: json['description'],
      harmonyType: json['harmony_type'] ?? 'Harmonic Match',
      harmonyLabel: json['harmony_label'] ?? 'Harmoni Serasi',
      stylingReason: json['styling_reason'] ?? '',
      deltaE: (json['delta_e'] as num?)?.toDouble() ?? 0.0,
      matchPercentage: (json['match_percentage'] as num?)?.toInt() ?? 80,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subCategory': subCategory,
      'articleType': articleType,
      'baseColour': baseColour,
      'hex_code': hexCode,
      'image_url': imageUrl,
      'description': description,
      'harmony_type': harmonyType,
      'harmony_label': harmonyLabel,
      'styling_reason': stylingReason,
      'delta_e': deltaE,
      'match_percentage': matchPercentage,
    };
  }
}
