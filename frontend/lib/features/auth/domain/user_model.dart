class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.username,
  });

  final int id;
  final String name;
  final String phone;
  final String? username;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      username: json['username'] as String?,
    );
  }
}
