/// Konstanta route path aplikasi.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String plants = '/plants';
  static const String plantForm = '/plants/form';

  static const String growthLogs = '/plants/:plantId/growth-logs';
  static const String growthLogForm = '/plants/:plantId/growth-logs/form';
}
