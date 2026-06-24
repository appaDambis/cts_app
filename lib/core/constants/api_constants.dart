/// Centralized API endpoint constants.
/// The base URL can be overridden at build time using:
///   flutter run --dart-define=API_BASE_URL=http://your-server:8503
class ApiConstants {
  ApiConstants._();

  /// Base URL for the Spring Boot backend.
  /// For Android emulator use http://10.0.2.2:8503 to reach host localhost.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.0.109:8503',
  );

  // ── Auth ──
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // ── Tickets ──
  static const String tickets = '/tickets';
  static const String myTickets = '/tickets/my';

  // ── Chat ──
  static const String chat = '/chat';
}
