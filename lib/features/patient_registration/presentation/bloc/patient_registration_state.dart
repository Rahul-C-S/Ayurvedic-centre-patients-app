import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/entities/treatment.dart';
import 'package:ayurvedic_centre_patients_app/core/common/entities/branch.dart';

abstract class PatientRegistrationState {}

class PatientRegistrationInitial extends PatientRegistrationState {}

class PatientRegistrationLoading extends PatientRegistrationState {}

class TreatmentsAndBranchesLoaded extends PatientRegistrationState {
  final List<Treatment> treatments;
  final List<Branch> branches;

  TreatmentsAndBranchesLoaded({
    required this.treatments,
    required this.branches,
  });
}

class TreatmentsAndBranchesFailure extends PatientRegistrationState {
  final String message;

  TreatmentsAndBranchesFailure(this.message);
}

class PatientRegistrationSuccess extends PatientRegistrationState {
  final String message;

  PatientRegistrationSuccess(this.message);
}

class PatientRegistrationFailure extends PatientRegistrationState {
  final String message;

  PatientRegistrationFailure(this.message);
}
