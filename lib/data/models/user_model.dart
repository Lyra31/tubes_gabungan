class UserModel {
  final int? id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? token;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatar_url']?.toString(),
      token: json['token'],
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool clearAvatar = false,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatar_url': avatarUrl,
      };
}
