class HarmonyTargetModel {
  final String name;
  final String label;
  final String description;
  final String hex;
  final Map<String, dynamic>? lab;

  const HarmonyTargetModel({
    required this.name,
    required this.label,
    required this.description,
    required this.hex,
    this.lab,
  });

  factory HarmonyTargetModel.fromJson(Map<String, dynamic> json) {
    return HarmonyTargetModel(
      name: json['name'] ?? '',
      label: json['label'] ?? '',
      description: json['description'] ?? '',
      hex: json['hex'] ?? '#000000',
      lab: json['lab'] is Map<String, dynamic> ? json['lab'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'label': label,
      'description': description,
      'hex': hex,
      'lab': lab,
    };
  }
}
