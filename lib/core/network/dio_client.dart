import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../services/storage_service.dart';

/// Configured Dio HTTP client with auth, error, and logging interceptors.
class DioClient {
  late final Dio _dio;
  final StorageService _storageService;

  /// Called when a 401 response is received – the app should redirect to login.
  VoidCallback? onUnauthorized;

  DioClient(this._storageService) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.addAll([
      _authInterceptor(),
      _errorInterceptor(),
      if (kDebugMode) _loggingInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  // ── Interceptors ─────────────────────────────────────────────────────

  /// Attaches the JWT Bearer token to every outgoing request.
  InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storageService.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    );
  }

  /// Intercepts 401 responses to trigger logout / redirect.
  InterceptorsWrapper _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          await _storageService.clearAll();
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    );
  }

  /// Debug-only request/response logger.
  LogInterceptor _loggingInterceptor() {
    return LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    );
  }
}
