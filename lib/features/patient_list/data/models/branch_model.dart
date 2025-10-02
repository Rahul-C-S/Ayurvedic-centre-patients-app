import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/branch.dart';

class BranchModel extends Branch {
  const BranchModel({
    required super.id,
    required super.name,
    required super.patientsCount,
    required super.location,
    required super.phone,
    required super.mail,
    required super.address,
    required super.gst,
    required super.isActive,
  });

  factory BranchModel.fromMap(Map<String, dynamic> map) {
    return BranchModel(
      id: map['id'] as int? ?? 0,
      name: map['name'] as String? ?? '',
      patientsCount: map['patients_count'] as int? ?? 0,
      location: map['location'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      mail: map['mail'] as String? ?? '',
      address: map['address'] as String? ?? '',
      gst: map['gst'] as String? ?? '',
      isActive: map['is_active'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'patients_count': patientsCount,
      'location': location,
      'phone': phone,
      'mail': mail,
      'address': address,
      'gst': gst,
      'is_active': isActive,
    };
  }
}
