import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient_detail.dart';

class PatientDetailModel extends PatientDetail {
  const PatientDetailModel({
    required super.id,
    required super.male,
    required super.female,
    required super.patient,
    required super.treatment,
    required super.treatmentName,
  });

  factory PatientDetailModel.fromMap(Map<String, dynamic> map) {
    return PatientDetailModel(
      id: map['id'] as int? ?? 0,
      male: map['male'] as String? ?? '',
      female: map['female'] as String? ?? '',
      patient: map['patient'] as int? ?? 0,
      treatment: map['treatment'] as int? ?? 0,
      treatmentName: map['treatment_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'male': male,
      'female': female,
      'patient': patient,
      'treatment': treatment,
      'treatment_name': treatmentName,
    };
  }
}
