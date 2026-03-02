/// Модель пользователя (API docs/API.md)
class User {
  const User({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      isActive: json['is_active'] as bool? ?? false,
      createdAt: json['created_at'] as String,
    );
  }

  final String id;
  final String phone;
  final String name;
  final String role;
  final bool isActive;
  final String createdAt;

  bool get isPassenger => role == 'passenger';
  bool get isDriver => role == 'driver';

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'name': name,
        'role': role,
        'is_active': isActive,
        'created_at': createdAt,
      };
}
