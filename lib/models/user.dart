// lib/models/user.dart
class UserModel {
  final String id;    // UUID de auth.users
  final String name;
  final String email;
  final String role;  // trabajador | empleador | admin

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    id: m['id'] as String,
    name: (m['name'] ?? '') as String,
    email: (m['email'] ?? '') as String,
    role: (m['role'] ?? 'trabajador') as String,
  );
}
