import 'dart:convert';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/login_response.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/models/user_model.dart';

class LoginResponseModel extends LoginResponse {
  const LoginResponseModel({
    required super.status,
    required super.message,
    required super.token,
    required super.isSuperuser,
    required super.userDetails,
  });

  factory LoginResponseModel.fromMap(Map<String, dynamic> map) {
    return LoginResponseModel(
      status: map['status'] as bool? ?? false,
      message: map['message'] as String? ?? '',
      token: map['token'] as String? ?? '',
      isSuperuser: map['is_superuser'] as bool? ?? false,
      userDetails: UserModel.fromMap(map['user_details'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'message': message,
      'token': token,
      'is_superuser': isSuperuser,
      'user_details': (userDetails as UserModel).toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory LoginResponseModel.fromJson(String source) =>
      LoginResponseModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
