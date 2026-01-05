import 'package:go_router/go_router.dart';
import 'package:drowsiness_detection_app/features/splash/splash_page.dart';
import 'package:drowsiness_detection_app/features/auth/login_page.dart';
import 'package:drowsiness_detection_app/features/home/home_page.dart';
import 'package:drowsiness_detection_app/features/detection/detection_page.dart';

/// App router configuration
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),

      // Login
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),

      // Home
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),

      // Detection
      GoRoute(
        path: '/detection',
        builder: (context, state) => const DetectionPage(),
      ),
    ],
  );
}
