import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/http_service.dart';
import 'package:ayurvedic_centre_patients_app/core/utils/log.dart';
import 'package:ayurvedic_centre_patients_app/config/constants/endpoints.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/models/login_response_model.dart';
import 'package:logger/logger.dart';

abstract interface class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final HttpService _httpService;

  AuthRemoteDataSourceImpl({required HttpService httpService})
      : _httpService = httpService;

  @override
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _httpService.post(
        Endpoints.login,
        body: {
          'username': username,
          'password': password,
        },
      );

      if (response.hasError && response.error != null) {
        throw ServerException(response.error!);
      }

      if (response.data == null) {
        throw const ServerException('No data received from server');
      }

      final data = response.data as Map<String, dynamic>;

      // Check if login was successful
      if (data['status'] == true) {
        final loginResponse = LoginResponseModel.fromMap(data);
        // Set auth token in HTTP service headers
        _httpService.setAuthToken(loginResponse.token);
        return loginResponse;
      } else {
        throw ServerException(data['message'] as String? ?? 'Login failed');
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
