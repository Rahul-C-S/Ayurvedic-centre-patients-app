import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/http_service.dart';
import 'package:ayurvedic_centre_patients_app/core/utils/log.dart';
import 'package:ayurvedic_centre_patients_app/config/constants/endpoints.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/models/patient_model.dart';
import 'package:logger/logger.dart';

abstract interface class PatientRemoteDataSource {
  Future<List<PatientModel>> getPatients();
}

class PatientRemoteDataSourceImpl implements PatientRemoteDataSource {
  final HttpService _httpService;

  PatientRemoteDataSourceImpl({required HttpService httpService})
      : _httpService = httpService;

  @override
  Future<List<PatientModel>> getPatients() async {
    try {
      final response = await _httpService.get(Endpoints.patientList);

      if (response.hasError && response.error != null) {
        throw ServerException(response.error!);
      }

      if (response.data == null) {
        throw const ServerException('No data received from server');
      }

      final data = response.data as Map<String, dynamic>;

      // Check if request was successful
      if (data['status'] == true) {
        final patientsData = data['patient'] as List<dynamic>?;
        if (patientsData == null) {
          return [];
        }

        return patientsData
            .map((patient) => PatientModel.fromMap(patient as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(data['message'] as String? ?? 'Failed to fetch patients');
      }
    } catch (e, s) {
      Log.custom(Level.error, s.toString());
      if (e is AppException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
