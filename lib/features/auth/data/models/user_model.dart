import 'dart:convert';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.username,
    super.phone,
    super.email,
    super.address,
    required super.isAdmin,
    required super.isActive,
    super.lastLogin,
    required super.createdAt,
    required super.updatedAt,
    super.branch,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int? ?? 0,
      name: map['name'] as String? ?? '',
      username: map['username'] as String? ?? '',
      phone: map['phone'] as String?,
      email: map['mail'] as String?,
      address: map['address'] as String?,
      isAdmin: map['is_admin'] as bool? ?? false,
      isActive: map['is_active'] as bool? ?? true,
      lastLogin: map['last_login'] as String?,
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
      branch: map['branch'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'phone': phone,
      'mail': email,
      'address': address,
      'is_admin': isAdmin,
      'is_active': isActive,
      'last_login': lastLogin,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'branch': branch,
    };
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
