import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/login_response.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, LoginResponse>> login({
    required String username,
    required String password,
  });

  Future<Either<Failure, User?>> getLocalUser();

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, bool>> isLoggedIn();
}
