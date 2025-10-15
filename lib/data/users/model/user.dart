class User {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String passwordHash;
  final String createdAt;
  final String updatedAt;

  User({
    required this.id,
    required this.email,
    this.phone,
    required this.fullName,
    required this.passwordHash,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      phone: json['phone'],
      fullName: json['full_name'],
      passwordHash: json['password_hash'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
