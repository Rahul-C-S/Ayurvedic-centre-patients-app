import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/repositories/patient_registration_repository.dart';

class RegisterPatientParams {
  final String name;
  final String executive;
  final String payment;
  final String phone;
  final String address;
  final double totalAmount;
  final double discountAmount;
  final double advanceAmount;
  final double balanceAmount;
  final String dateNdTime;
  final String male;
  final String female;
  final int branch;
  final String treatments;

  RegisterPatientParams({
    required this.name,
    required this.executive,
    required this.payment,
    required this.phone,
    required this.address,
    required this.totalAmount,
    required this.discountAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.dateNdTime,
    required this.male,
    required this.female,
    required this.branch,
    required this.treatments,
  });
}

class RegisterPatient implements UseCase<String, RegisterPatientParams> {
  final PatientRegistrationRepository _repository;

  RegisterPatient(this._repository);

  @override
  Future<Either<Failure, String>> call(RegisterPatientParams params) async {
    return await _repository.registerPatient(
      name: params.name,
      executive: params.executive,
      payment: params.payment,
      phone: params.phone,
      address: params.address,
      totalAmount: params.totalAmount,
      discountAmount: params.discountAmount,
      advanceAmount: params.advanceAmount,
      balanceAmount: params.balanceAmount,
      dateNdTime: params.dateNdTime,
      male: params.male,
      female: params.female,
      branch: params.branch,
      treatments: params.treatments,
    );
  }
}
