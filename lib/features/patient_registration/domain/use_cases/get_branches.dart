import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/core/common/entities/branch.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/repositories/patient_registration_repository.dart';

class GetBranches implements UseCase<List<Branch>, NoParams> {
  final PatientRegistrationRepository _repository;

  GetBranches(this._repository);

  @override
  Future<Either<Failure, List<Branch>>> call(NoParams params) async {
    return await _repository.getBranches();
  }
}
