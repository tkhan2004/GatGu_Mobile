import 'package:go_router/go_router.dart';
import 'package:drowsiness_detection_app/features/splash/splash_page.dart';
import 'package:drowsiness_detection_app/features/auth/login_page.dart';
import 'package:drowsiness_detection_app/features/auth/register_page.dart';
import 'package:drowsiness_detection_app/features/mode_selection/mode_selection_page.dart';
import 'package:drowsiness_detection_app/features/home/home_page.dart';
import 'package:drowsiness_detection_app/features/detection/detection_page.dart';
import 'package:drowsiness_detection_app/features/history/history_page.dart';
import 'package:drowsiness_detection_app/features/analytics/analytics_page.dart';
import 'package:drowsiness_detection_app/features/settings/settings_page.dart';
import 'package:drowsiness_detection_app/features/contacts/contacts_page.dart';
import 'package:drowsiness_detection_app/features/trip_summary/trip_summary_page.dart';

/// App router configuration
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/mode-selection',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),

      // Authentication
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // Mode Selection
      GoRoute(
        path: '/mode-selection',
        builder: (context, state) => const ModeSelectionPage(),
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

      // Trip Summary
      GoRoute(
        path: '/trip-summary',
        builder: (context, state) => const TripSummaryPage(),
      ),

      // History
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),

      // Analytics
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsPage(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),

      // Contacts
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const ContactsPage(),
      ),
    ],
  );
}
