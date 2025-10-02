import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/repositories/patient_repository.dart';

class FetchPatients implements UseCase<List<Patient>, NoParams> {
  final PatientRepository _repository;

  FetchPatients(this._repository);

  @override
  Future<Either<Failure, List<Patient>>> call(NoParams params) async {
    return await _repository.getPatients();
  }
}
