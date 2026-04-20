import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/plant_list_screen.dart';
import '../screens/plant_form_screen.dart';
import '../screens/growth_log_list_screen.dart';
import '../screens/growth_log_form_screen.dart';

/// Konfigurasi GoRouter aplikasi.
class AppRouter {
  static GoRouter getRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: AppRoutes.login,
      refreshListenable: authProvider, // Listen perubahan auth state
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isAuthRoute = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.register;

        if (!isAuthenticated && !isAuthRoute) {
          return AppRoutes.login;
        }

        if (isAuthenticated && isAuthRoute) {
          return AppRoutes.dashboard;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.plants,
          builder: (context, state) => const PlantListScreen(),
        ),
        GoRoute(
          path: AppRoutes.plantForm,
          builder: (context, state) {
            final id = state.uri.queryParameters['id'];
            return PlantFormScreen(plantId: id);
          },
        ),
        GoRoute(
          path: '/plants/:plantId/growth-logs',
          builder: (context, state) {
            final plantId = state.pathParameters['plantId']!;
            return GrowthLogListScreen(plantId: plantId);
          },
        ),
        GoRoute(
          path: '/plants/:plantId/growth-logs/form',
          builder: (context, state) {
            final plantId = state.pathParameters['plantId']!;
            final id = state.uri.queryParameters['id'];
            final plantName = state.uri.queryParameters['plantName'] ?? 'Tanaman';
            return GrowthLogFormScreen(
              plantId: plantId,
              id: id,
              plantName: plantName,
            );
          },
        ),
      ],
    );
  }
}
