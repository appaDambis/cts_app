/// Application-wide constants and secure-storage keys.
class AppConstants {
  AppConstants._();

  static const String appName = 'SupportAI';
  static const String appVersion = '1.0.0';

  // ── Secure Storage Keys ──
  static const String tokenKey = 'auth_token';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String themeModeKey = 'theme_mode';
}
