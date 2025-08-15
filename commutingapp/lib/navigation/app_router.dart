// lib/navigation/app_router.dart
import 'package:commutingapp/screens/auth/login_screen.dart';
import 'package:commutingapp/screens/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:commutingapp/screens/faculty/dashboard_screen.dart';
import 'package:commutingapp/screens/faculty/log_commute_screen.dart';
import 'package:commutingapp/screens/faculty/log_performance_screen.dart';
import 'package:commutingapp/screens/faculty/commutes_list_screen.dart';
import 'package:commutingapp/screens/faculty/performance_history_screen.dart';
import 'package:commutingapp/screens/faculty/profile_screen.dart';
import 'package:commutingapp/screens/admin/admin_dashboard.dart';
import 'package:commutingapp/screens/shared/splash_screen.dart';


class AppRouter {
  /// Generates routes for the application based on the route name.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Core & Authentication Routes
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      // Faculty User Routes
      case '/faculty/dashboard':
        return MaterialPageRoute(builder: (_) => const FacultyDashboard());
      case '/faculty/log_commute':
        // Note: Arguments for editing are passed via settings and retrieved in the screen.
        return MaterialPageRoute(builder: (_) => const LogCommuteScreen());
      case '/faculty/log_performance':
        return MaterialPageRoute(builder: (_) => const LogPerformanceScreen());
      case '/faculty/commutes':
        return MaterialPageRoute(builder: (_) => const CommutesListScreen());
      case '/faculty/performance':
        return MaterialPageRoute(builder: (_) => const PerformanceHistoryScreen());
      case '/faculty/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      // Admin User Routes
      case '/admin/dashboard':
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      
      // Default case for unknown routes
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}