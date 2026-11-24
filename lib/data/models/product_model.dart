class ProductModel {
  final int id;
  final String name;
  final String subCategory;
  final String articleType;
  final String baseColour;
  final String hexCode;
  final String imageUrl;
  final String? description;

  const ProductModel({
    required this.id,
    required this.name,
    required this.subCategory,
    required this.articleType,
    required this.baseColour,
    required this.hexCode,
    required this.imageUrl,
    this.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      subCategory: json['subCategory'] ?? '',
      articleType: json['articleType'] ?? '',
      baseColour: json['baseColour'] ?? '',
      hexCode: json['hex_code'] ?? '#000000',
      imageUrl: json['image_url'] ?? '',
      description: json['description'],
    );
  }
}
