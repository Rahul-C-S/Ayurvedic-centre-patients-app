import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/register_patient.dart';

abstract class PatientRegistrationEvent {}

class FetchTreatmentsAndBranches extends PatientRegistrationEvent {}

class RegisterPatientEvent extends PatientRegistrationEvent {
  final RegisterPatientParams params;

  RegisterPatientEvent(this.params);
}
