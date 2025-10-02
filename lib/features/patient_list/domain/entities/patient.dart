import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/branch.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient_detail.dart';

class Patient {
  final int id;
  final List<PatientDetail> patientDetailsSet;
  final Branch branch;
  final String user;
  final String payment;
  final String name;
  final String phone;
  final String address;
  final String? price;
  final int totalAmount;
  final int discountAmount;
  final int advanceAmount;
  final int balanceAmount;
  final String dateNdTime;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const Patient({
    required this.id,
    required this.patientDetailsSet,
    required this.branch,
    required this.user,
    required this.payment,
    required this.name,
    required this.phone,
    required this.address,
    this.price,
    required this.totalAmount,
    required this.discountAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.dateNdTime,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
}
