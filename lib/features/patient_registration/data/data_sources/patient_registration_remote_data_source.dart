import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/http_service.dart';
import 'package:ayurvedic_centre_patients_app/core/utils/log.dart';
import 'package:ayurvedic_centre_patients_app/config/constants/endpoints.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/data/models/treatment_model.dart';
import 'package:ayurvedic_centre_patients_app/core/common/models/branch_model.dart';
import 'package:logger/logger.dart';

abstract interface class PatientRegistrationRemoteDataSource {
  Future<List<TreatmentModel>> getTreatments();
  Future<List<BranchModel>> getBranches();
  Future<String> registerPatient({
    required String name,
    required String executive,
    required String payment,
    required String phone,
    required String address,
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
    required String dateNdTime,
    required String male,
    required String female,
    required int branch,
    required String treatments,
  });
}

class PatientRegistrationRemoteDataSourceImpl
    implements PatientRegistrationRemoteDataSource {
  final HttpService _httpService;

  PatientRegistrationRemoteDataSourceImpl({required HttpService httpService})
      : _httpService = httpService;

  @override
  Future<List<TreatmentModel>> getTreatments() async {
    try {
      final response = await _httpService.get(Endpoints.treatmentList);

      if (response.hasError && response.error != null) {
        throw ServerException(response.error!);
      }

      if (response.data == null) {
        throw const ServerException('No data received from server');
      }

      final data = response.data as Map<String, dynamic>;

      if (data['status'] == true) {
        final treatmentsData = data['treatments'] as List<dynamic>?;
        if (treatmentsData == null) {
          return [];
        }

        return treatmentsData
            .map((treatment) =>
                TreatmentModel.fromMap(treatment as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
            data['message'] as String? ?? 'Failed to fetch treatments');
      }
    } catch (e, s) {
      Log.custom(Level.error, s.toString());
      if (e is AppException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<BranchModel>> getBranches() async {
    try {
      final response = await _httpService.get(Endpoints.branchList);

      if (response.hasError && response.error != null) {
        throw ServerException(response.error!);
      }

      if (response.data == null) {
        throw const ServerException('No data received from server');
      }

      final data = response.data as Map<String, dynamic>;

      if (data['status'] == true) {
        final branchesData = data['branches'] as List<dynamic>?;
        if (branchesData == null) {
          return [];
        }

        return branchesData
            .map((branch) =>
                BranchModel.fromMap(branch as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
            data['message'] as String? ?? 'Failed to fetch branches');
      }
    } catch (e, s) {
      Log.custom(Level.error, s.toString());
      if (e is AppException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<String> registerPatient({
    required String name,
    required String executive,
    required String payment,
    required String phone,
    required String address,
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
    required String dateNdTime,
    required String male,
    required String female,
    required int branch,
    required String treatments,
  }) async {
    try {
      final response = await _httpService.post(
        Endpoints.patientUpdate,
        body: {
          'name': name,
          'excecutive': executive,
          'payment': payment,
          'phone': phone,
          'address': address,
          'total_amount': totalAmount.toInt().toString(),
          'discount_amount': discountAmount.toInt().toString(),
          'advance_amount': advanceAmount.toInt().toString(),
          'balance_amount': balanceAmount.toInt().toString(),
          'date_nd_time': dateNdTime,
          'id': '',
          'male': male,
          'female': female,
          'branch': branch.toString(),
          'treatments': treatments,
        },
      );

      if (response.hasError && response.error != null) {
        throw ServerException(response.error!);
      }

      if (response.data == null) {
        throw const ServerException('No data received from server');
      }

      final data = response.data as Map<String, dynamic>;

      if (data['status'] == true) {
        return data['message'] as String? ?? 'Patient registered successfully';
      } else {
        throw ServerException(
            data['message'] as String? ?? 'Failed to register patient');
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
