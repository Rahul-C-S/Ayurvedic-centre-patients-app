import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/login_response.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/repositories/auth_repository.dart';

class Login implements UseCase<LoginResponse, LoginParams> {
  final AuthRepository _repository;

  Login(this._repository);

  @override
  Future<Either<Failure, LoginResponse>> call(LoginParams params) async {
    return await _repository.login(
      username: params.username,
      password: params.password,
    );
  }
}

class LoginParams {
  final String username;
  final String password;

  LoginParams({
    required this.username,
    required this.password,
  });
}
