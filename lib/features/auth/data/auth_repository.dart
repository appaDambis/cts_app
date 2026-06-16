import 'dart:developer';

import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/storage_service.dart';
import '../models/auth_response.dart';

/// Repository handling authentication API calls and token persistence.
class AuthRepository {
  final DioClient _dioClient;
  final StorageService _storageService;

  AuthRepository(this._dioClient, this._storageService);

  /// POST /auth/login
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final authResponse = AuthResponse.fromJson(response.data);

      // Persist token and email
      await _storageService.saveToken(authResponse.token);
      await _storageService.saveUserEmail(email);

      return authResponse;
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Login failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// POST /auth/register
  Future<AuthResponse> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.register,
        data: {'name': name, 'email': email, 'password': password},
      );
      log(response.data.toString());
      final authResponse = AuthResponse.fromJson(response.data);

      // Persist token and user info
      await _storageService.saveToken(authResponse.token);
      await _storageService.saveUserName(name);
      await _storageService.saveUserEmail(email);

      return authResponse;
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ?? 'Registration failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Checks whether a valid token exists in secure storage.
  Future<bool> hasToken() async {
    final token = await _storageService.getToken();
    return token != null && token.isNotEmpty;
  }

  /// Clears all persisted auth data.
  Future<void> logout() async {
    await _storageService.clearAll();
  }
}
