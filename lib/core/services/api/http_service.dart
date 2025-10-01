import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/api_response.dart';
import 'package:ayurvedic_centre_patients_app/core/utils/log.dart';
import 'package:logger/logger.dart';

class HttpService {
  final http.Client _client;

  HttpService({http.Client? client}) : _client = client ?? http.Client();

  static Map<String, String> get defaultHeaders => {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      };

  Future<ApiResponse<dynamic>> get(
    String url, {
    Map<String, String>? headers,
    String? token,
  }) async {
    try {
      Log.info('GET Request: $url');

      final requestHeaders = headers ?? Map<String, String>.from(defaultHeaders);

      // Add token to headers if provided
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: requestHeaders,
      );

      return _handleResponse(response);
    } catch (e, s) {
      Log.custom(Level.error, s.toString());
      return ApiResponse.failure(e.toString());
    }
  }

  Future<ApiResponse<dynamic>> post(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? body,
    String? token,
  }) async {
    try {
      Log.info('POST Request: $url');
      Log.debug('Body: $body');

      final requestHeaders = headers ?? Map<String, String>.from(defaultHeaders);

      // Add token to headers if provided
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }

      final response = await _client.post(
        Uri.parse(url),
        headers: requestHeaders,
        body: body,
      );

      return _handleResponse(response);
    } catch (e, s) {
      Log.custom(Level.error, s.toString());
      return ApiResponse.failure(e.toString());
    }
  }

  ApiResponse<dynamic> _handleResponse(http.Response response) {
    Log.info('Response Status: ${response.statusCode}');
    Log.debug('Response Body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data, statusCode: response.statusCode);
      } catch (e) {
        Log.error('JSON Decode Error', e);
        return ApiResponse.failure(
          'Failed to parse response',
          statusCode: response.statusCode,
        );
      }
    } else if (response.statusCode == 401) {
      throw const UnauthorizedException('Unauthorized access');
    } else {
      final error = _extractErrorMessage(response.body);
      return ApiResponse.failure(
        error,
        statusCode: response.statusCode,
      );
    }
  }

  String _extractErrorMessage(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      } else if (data is Map && data.containsKey('error')) {
        return data['error'];
      }
      return 'Server error occurred';
    } catch (e) {
      return 'Server error occurred';
    }
  }

  void dispose() {
    _client.close();
  }
}
