import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/entities/treatment.dart';
import 'package:ayurvedic_centre_patients_app/core/common/entities/branch.dart';

abstract class PatientRegistrationRepository {
  Future<Either<Failure, List<Treatment>>> getTreatments();
  Future<Either<Failure, List<Branch>>> getBranches();
  Future<Either<Failure, String>> registerPatient({
    required String name,
    required String executive,
    required String payment,
    required String phone,
    required String address,
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
    required String dateNdTime,
    required String male,
    required String female,
    required int branch,
    required String treatments,
  });
}
