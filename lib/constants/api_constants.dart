/// Konstanta konfigurasi API.
class ApiConstants {
  ApiConstants._();

  /// Base URL API
  /// TODO: Ganti dengan URL production saat deploy
  static const String baseUrl = 'http://192.168.90.185:3000/api/v1';

  /// Timeout untuk request (dalam detik)
  static const int timeoutSeconds = 30;

  /// Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  /// Plants endpoints
  static const String plants = '/plants';

  /// Growth logs endpoints
  static const String growthLogs = '/growth-logs';
}
