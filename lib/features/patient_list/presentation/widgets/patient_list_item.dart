import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';

class PatientListItem extends StatelessWidget {
  final Patient patient;
  final int index;
  final VoidCallback onViewDetails;

  const PatientListItem({
    super.key,
    required this.patient,
    required this.index,
    required this.onViewDetails,
  });

  String _formatDate(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateTime.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Index and Name - BOLD
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${index + 1}.',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  patient.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Package name in green - BIG
          if (patient.patientDetailsSet.isNotEmpty &&
              patient.patientDetailsSet.first.treatmentName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                patient.patientDetailsSet.first.treatmentName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF006837),
                  height: 1.3,
                ),
              ),
            ),

          // Date and User in same row
          Row(
            children: [
              // Date with calendar icon (only show if date is not null/empty)
              if (patient.dateNdTime.isNotEmpty) ...[
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: Color(0xFFF24E1E),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(patient.dateNdTime),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 20),
              ],
              // User with people icon
              const Icon(
                Icons.person_outline,
                size: 16,
                color: Color(0xFFF24E1E),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  patient.user,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Divider
          Divider(
            color: Colors.black.withValues(alpha: 0.1),
            height: 1,
          ),
          const SizedBox(height: 16),

          // View booking details button
          InkWell(
            onTap: onViewDetails,
            child: Row(
              children: [
                const Text(
                  'View Booking Details',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
