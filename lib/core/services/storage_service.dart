import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Wrapper around [FlutterSecureStorage] for token and user data persistence.
class StorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Token ──

  Future<void> saveToken(String token) =>
      _storage.write(key: AppConstants.tokenKey, value: token);

  Future<String?> getToken() =>
      _storage.read(key: AppConstants.tokenKey);

  Future<void> deleteToken() =>
      _storage.delete(key: AppConstants.tokenKey);

  // ── User Info ──

  Future<void> saveUserName(String name) =>
      _storage.write(key: AppConstants.userNameKey, value: name);

  Future<String?> getUserName() =>
      _storage.read(key: AppConstants.userNameKey);

  Future<void> saveUserEmail(String email) =>
      _storage.write(key: AppConstants.userEmailKey, value: email);

  Future<String?> getUserEmail() =>
      _storage.read(key: AppConstants.userEmailKey);

  // ── Theme ──

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: AppConstants.themeModeKey, value: mode);

  Future<String?> getThemeMode() =>
      _storage.read(key: AppConstants.themeModeKey);

  // ── Clear All ──

  Future<void> clearAll() => _storage.deleteAll();
}
