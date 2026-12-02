import '../core/constants/role_constants.dart';

class UserModel {
  final String id;
  final String name;
  final String username;
  final String email;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part[0]).join().toUpperCase();
  }
}