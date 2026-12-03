import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/app/global_cubits.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isCustomer => role == UserRole.customer;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String?;
    final parsedRole = UserRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => UserRole.customer,
    );

    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: parsedRole,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
      };

  @override
  List<Object?> get props => [id, name, email, role];
}