import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';

abstract class PatientListState {}

class PatientListInitial extends PatientListState {}

class PatientListLoading extends PatientListState {}

class PatientListSuccess extends PatientListState {
  final List<Patient> patients;

  PatientListSuccess({required this.patients});
}

class PatientListFailure extends PatientListState {
  final String message;

  PatientListFailure({required this.message});
}
