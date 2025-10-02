import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';

abstract interface class PatientRepository {
  Future<Either<Failure, List<Patient>>> getPatients();
}
