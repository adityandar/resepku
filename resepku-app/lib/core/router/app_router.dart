import 'package:go_router/go_router.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/features/index.dart';

// GoRouter configuration
final router = GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => SplashScreen(),
    ),
    GoRoute(path: AppRoutes.login, builder: (context, state) => LoginScreen()),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => RegisterScreen(),
    ),
    GoRoute(path: AppRoutes.home, builder: (context, state) => HomeScreen()),
  ],
);
