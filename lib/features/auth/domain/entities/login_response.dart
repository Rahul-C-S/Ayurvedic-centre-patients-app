import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/user.dart';

class LoginResponse {
  final bool status;
  final String message;
  final String token;
  final bool isSuperuser;
  final User userDetails;

  const LoginResponse({
    required this.status,
    required this.message,
    required this.token,
    required this.isSuperuser,
    required this.userDetails,
  });
}
