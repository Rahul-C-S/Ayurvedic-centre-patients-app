import 'package:ayurvedic_centre_patients_app/features/auth/data/models/login_response_model.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/models/user_model.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/data_sources/auth_remote_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/data_sources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<Either<Failure, LoginResponseModel>> login({
    required String username,
    required String password,
  }) async {
    try {
      final loginResponse = await _remoteDataSource.login(
        username: username,
        password: password,
      );

      // Save user details and token locally
      await _localDataSource.saveUser(loginResponse.userDetails as UserModel);
      await _localDataSource.saveToken(loginResponse.token);

      return right(loginResponse);
    } on ServerException catch (e) {
      return left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel?>> getLocalUser() async {
    try {
      final user = await _localDataSource.getUser();
      return right(user);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _localDataSource.deleteUser();
      return right(null);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isLoggedIn() async {
    try {
      final isLoggedIn = await _localDataSource.isLoggedIn();
      return right(isLoggedIn);
    } catch (e) {
      return right(false);
    }
  }
}
