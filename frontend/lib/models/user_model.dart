class UserModel {
  final String id;
  final String username;
  final String email;
  final String phone;
  final String role;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.role,
    required this.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json["id"]?.toString() ?? "",
      username: json["username"]?.toString() ?? "User",
      email: json["email"]?.toString() ?? "",
      phone: json["phone"]?.toString() ?? "",
      role: json["role"]?.toString() ?? "DONOR",
      isVerified: json["is_verified"] ?? false,
    );
  }
}
