import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../shared_preference_service.dart';

class AuthService {
  final Dio dio;

  AuthService(this.dio);

  /// User Sign-Up
  Future<Map<String, dynamic>> signUp({
    required String name,
    required String phoneNumber,
    required String password,
    required String role,
  }) async {
    try {
      Logger().d('SignUp Request: phone=$phoneNumber, role=$role, name=$name');

      final response = await dio.post(
        '/auth/sign-up',
        data: {
          'phoneNumber': phoneNumber,
          'password': password,
          'fullName': name,
          'role': role,
        },
      );

      Logger().d('SignUp Response Status: ${response.statusCode}');
      Logger().d('SignUp Response Data: ${response.data}');

      // Response data mavjudligini tekshirish
      if (response.data == null) {
        return {
          'error': 'Empty response from server',
          'message': 'Server returned empty response',
          'status': response.statusCode ?? 500,
        };
      }

      // Token mavjudligini tekshirish va saqlash
      if (response.data is Map && response.data.containsKey('token')) {
        try {
          final newToken = response.data['token'] as String;
          await ShPService.saveToken(newToken);
          Logger().d('Token saved successfully');
        } catch (e) {
          Logger().e('Failed to save token: $e');
          // Token saqlanmasa ham response qaytaramiz
        }
      }

      // Response data ni Map<String, dynamic> ga convert qilish
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data);
      } else {
        return {
          'error': 'Invalid response format',
          'message': 'Server returned unexpected data format',
          'status': response.statusCode ?? 500,
          'data': response.data,
        };
      }

    } on DioException catch (e) {
      Logger().e('SignUp DioException: ${e.type}, ${e.message}');
      Logger().e('SignUp Error Response: ${e.response?.data}');
      Logger().e('SignUp Status Code: ${e.response?.statusCode}');

      // Error response formatting
      Map<String, dynamic> errorResponse = {
        'status': e.response?.statusCode ?? 500,
      };

      // Response data parsing
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          final responseData = Map<String, dynamic>.from(e.response!.data);

          // Message extraction
          if (responseData.containsKey('message')) {
            errorResponse['message'] = responseData['message'];
          } else if (responseData.containsKey('error')) {
            errorResponse['message'] = responseData['error'];
          } else {
            errorResponse['message'] = _getDefaultErrorMessage(e.response?.statusCode);
          }

          // Additional error info
          errorResponse.addAll(responseData);
        } else {
          errorResponse['message'] = e.response!.data.toString();
        }
      } else {
        // Network yoki boshqa xatoliklar
        errorResponse['message'] = _getDioErrorMessage(e);
      }

      return errorResponse;

    } catch (e) {
      Logger().e('SignUp Unexpected Error: $e');
      return {
        'error': 'Unexpected error occurred',
        'message': 'An unexpected error occurred during registration',
        'status': 500,
        'details': e.toString(),
      };
    }
  }

  /// User Log-In
  Future<Map<String, dynamic>> login({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      Logger().d('Login Request: phone=$phoneNumber');

      final response = await dio.post(
        '/auth/login',
        data: {
          'phoneNumber': phoneNumber,
          'password': password,
        },
      );

      Logger().d('Login Response Status: ${response.statusCode}');
      Logger().d('Login Response Data: ${response.data}');

      // Response data mavjudligini tekshirish
      if (response.data == null) {
        return {
          'error': 'Empty response from server',
          'message': 'Server returned empty response',
          'status': response.statusCode ?? 500,
        };
      }

      // Token mavjudligini tekshirish va saqlash
      if (response.data is Map && response.data.containsKey('token')) {
        try {
          final newToken = response.data['token'] as String;
          await ShPService.saveToken(newToken);
          Logger().d('Token saved successfully');
        } catch (e) {
          Logger().e('Failed to save token: $e');
          // Token saqlanmasa ham response qaytaramiz
        }
      }

      // Response data ni Map<String, dynamic> ga convert qilish
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data);
      } else {
        return {
          'error': 'Invalid response format',
          'message': 'Server returned unexpected data format',
          'status': response.statusCode ?? 500,
          'data': response.data,
        };
      }

    } on DioException catch (e) {
      Logger().e('Login DioException: ${e.type}, ${e.message}');
      Logger().e('Login Error Response: ${e.response?.data}');
      Logger().e('Login Status Code: ${e.response?.statusCode}');

      // Error response formatting
      Map<String, dynamic> errorResponse = {
        'status': e.response?.statusCode ?? 500,
      };

      // Response data parsing
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          final responseData = Map<String, dynamic>.from(e.response!.data);

          // Message extraction
          if (responseData.containsKey('message')) {
            errorResponse['message'] = responseData['message'];
          } else if (responseData.containsKey('error')) {
            errorResponse['message'] = responseData['error'];
          } else {
            errorResponse['message'] = _getDefaultErrorMessage(e.response?.statusCode);
          }

          // Additional error info
          errorResponse.addAll(responseData);
        } else {
          errorResponse['message'] = e.response!.data.toString();
        }
      } else {
        // Network yoki boshqa xatoliklar
        errorResponse['message'] = _getDioErrorMessage(e);
      }

      return errorResponse;

    } catch (e) {
      Logger().e('Login Unexpected Error: $e');
      return {
        'error': 'Unexpected error occurred',
        'message': 'An unexpected error occurred during login',
        'status': 500,
        'details': e.toString(),
      };
    }
  }

  // Helper methods
  String _getDefaultErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request data';
      case 401:
        return 'Incorrect phone number or password';
      case 403:
        return 'Access forbidden';
      case 404:
        return 'User not found';
      case 409:
        return 'Phone number already exists';
      case 422:
        return 'Validation error';
      case 429:
        return 'Too many requests. Please try again later';
      case 500:
        return 'Server error. Please try again later';
      case 502:
      case 503:
      case 504:
        return 'Server temporarily unavailable';
      default:
        return 'An error occurred. Please try again';
    }
  }

  String _getDioErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again';
      case DioExceptionType.receiveTimeout:
        return 'Server response timeout. Please try again';
      case DioExceptionType.badCertificate:
        return 'Security certificate error';
      case DioExceptionType.connectionError:
        return 'Connection failed. Please check your internet connection';
      case DioExceptionType.cancel:
        return 'Request was cancelled';
      default:
        return e.message ?? 'Network error occurred';
    }
  }
}