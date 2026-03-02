import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/car/add_car_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import 'app_routes.dart';

/// Конфигурация навигации
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (_, __) => const AuthScreen(),
    ),
    GoRoute(
      path: AppRoutes.addCar,
      builder: (_, __) => const AddCarScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (_, __) => const MainShell(),
    ),
  ],
);
