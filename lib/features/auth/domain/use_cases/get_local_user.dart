import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/user.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/repositories/auth_repository.dart';

class GetLocalUser implements UseCase<User?, NoParams> {
  final AuthRepository _repository;

  GetLocalUser(this._repository);

  @override
  Future<Either<Failure, User?>> call(NoParams params) async {
    return await _repository.getLocalUser();
  }
}
