import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/entities/treatment.dart';

class TreatmentModel extends Treatment {
  const TreatmentModel({
    required super.id,
    required super.name,
    required super.duration,
    required super.price,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TreatmentModel.fromMap(Map<String, dynamic> map) {
    return TreatmentModel(
      id: map['id'] as int? ?? 0,
      name: map['name'] as String? ?? '',
      duration: map['duration'] as String? ?? '',
      price: map['price'] as String? ?? '',
      isActive: map['is_active'] as bool? ?? false,
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
      'price': price,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
