import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/entities/treatment.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/repositories/patient_registration_repository.dart';

class GetTreatments implements UseCase<List<Treatment>, NoParams> {
  final PatientRegistrationRepository _repository;

  GetTreatments(this._repository);

  @override
  Future<Either<Failure, List<Treatment>>> call(NoParams params) async {
    return await _repository.getTreatments();
  }
}
