import 'dart:convert';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/models/branch_model.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/models/patient_detail_model.dart';

class PatientModel extends Patient {
  const PatientModel({
    required super.id,
    required super.patientDetailsSet,
    required super.branch,
    required super.user,
    required super.payment,
    required super.name,
    required super.phone,
    required super.address,
    super.price,
    required super.totalAmount,
    required super.discountAmount,
    required super.advanceAmount,
    required super.balanceAmount,
    required super.dateNdTime,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] as int? ?? 0,
      patientDetailsSet: (map['patientdetails_set'] as List<dynamic>?)
              ?.map((e) => PatientDetailModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      branch: BranchModel.fromMap(map['branch'] as Map<String, dynamic>? ?? {}),
      user: map['user'] as String? ?? '',
      payment: map['payment'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      price: map['price'] as String?,
      totalAmount: map['total_amount'] as int? ?? 0,
      discountAmount: map['discount_amount'] as int? ?? 0,
      advanceAmount: map['advance_amount'] as int? ?? 0,
      balanceAmount: map['balance_amount'] as int? ?? 0,
      dateNdTime: map['date_nd_time'] as String? ?? '',
      isActive: map['is_active'] as bool? ?? false,
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientdetails_set': patientDetailsSet.map((e) => (e as PatientDetailModel).toMap()).toList(),
      'branch': (branch as BranchModel).toMap(),
      'user': user,
      'payment': payment,
      'name': name,
      'phone': phone,
      'address': address,
      'price': price,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'advance_amount': advanceAmount,
      'balance_amount': balanceAmount,
      'date_nd_time': dateNdTime,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  String toJson() => json.encode(toMap());

  factory PatientModel.fromJson(String source) =>
      PatientModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
