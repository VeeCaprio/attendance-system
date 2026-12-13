class UserModel {
  final int id;
  final String name;
  final String email;
  final String? avatarUrl;
  final List<String> roles;
  final String? token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.roles = const [],
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatar_url'],
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'roles': roles,
      if (token != null) 'token': token,
    };
  }
}
