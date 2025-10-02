import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/services/storage/secure_storage_service.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/http_service.dart';
import 'package:ayurvedic_centre_patients_app/config/constants/app_constants.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/models/user_model.dart';

abstract interface class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  Future<void> saveToken(String token);
  Future<UserModel?> getUser();
  Future<String?> getToken();
  Future<void> deleteUser();
  Future<bool> isLoggedIn();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService _storageService;
  final HttpService _httpService;

  AuthLocalDataSourceImpl({
    required SecureStorageService storageService,
    required HttpService httpService,
  })  : _storageService = storageService,
        _httpService = httpService;

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await _storageService.write(
        AppConstants.userDataKey,
        user.toJson(),
      );
      await _storageService.write(
        AppConstants.isLoggedInKey,
        'true',
      );
    } catch (e) {
      throw CacheException('Failed to save user: $e');
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await _storageService.write(
        AppConstants.userTokenKey,
        token,
      );
    } catch (e) {
      throw CacheException('Failed to save token: $e');
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      final userJson = await _storageService.read(AppConstants.userDataKey);
      if (userJson == null) {
        return null;
      }
      final user = UserModel.fromJson(userJson);

      // Get and set token in HTTP service headers
      final token = await _storageService.read(AppConstants.userTokenKey);
      if (token != null) {
        _httpService.setAuthToken(token);
      }

      return user;
    } catch (e) {
      throw CacheException('Failed to get user: $e');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await _storageService.read(AppConstants.userTokenKey);
    } catch (e) {
      throw CacheException('Failed to get token: $e');
    }
  }

  @override
  Future<void> deleteUser() async {
    try {
      // Clear auth token from HTTP service headers
      _httpService.clearAuthToken();

      await _storageService.delete(AppConstants.userDataKey);
      await _storageService.delete(AppConstants.userTokenKey);
      await _storageService.delete(AppConstants.isLoggedInKey);
    } catch (e) {
      throw CacheException('Failed to delete user: $e');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      final isLoggedIn = await _storageService.read(AppConstants.isLoggedInKey);
      return isLoggedIn == 'true';
    } catch (e) {
      return false;
    }
  }
}
