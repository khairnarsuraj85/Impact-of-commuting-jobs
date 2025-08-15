// lib/navigation/app_router.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/navigation/admin_nav.dart';
import 'package:commutingapp/navigation/faculty_nav.dart';
import 'package:commutingapp/screens/admin/admin_dashboard.dart';
import 'package:commutingapp/screens/admin/department_comparison.dart';
import 'package:commutingapp/screens/admin/faculty_management.dart';
import 'package:commutingapp/screens/admin/reports_screen.dart';
import 'package:commutingapp/screens/auth/login_screen.dart';
import 'package:commutingapp/screens/auth/register_screen.dart';
import 'package:commutingapp/screens/faculty/commutes_list_screen.dart';
import 'package:commutingapp/screens/faculty/dashboard_screen.dart';
import 'package:commutingapp/screens/faculty/log_commute_screen.dart';
import 'package:commutingapp/screens/faculty/log_performance_screen.dart';
import 'package:commutingapp/screens/faculty/performance_history_screen.dart';
import 'package:commutingapp/screens/faculty/profile_screen.dart';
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
      case FacultyRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const FacultyDashboard());
      case FacultyRoutes.logCommute:
        return MaterialPageRoute(builder: (_) => const LogCommuteScreen());
      case FacultyRoutes.logPerformance:
        return MaterialPageRoute(builder: (_) => const LogPerformanceScreen());
      case FacultyRoutes.commutesList:
        return MaterialPageRoute(builder: (_) => const CommutesListScreen());
      case FacultyRoutes.performanceHistory:
        return MaterialPageRoute(builder: (_) => const PerformanceHistoryScreen());
      case FacultyRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      // Admin User Routes
      case AdminRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      case AdminRoutes.facultyManagement:
        return MaterialPageRoute(builder: (_) => const FacultyManagementScreen());
      case AdminRoutes.reports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());
      case AdminRoutes.departmentComparison:
        return MaterialPageRoute(builder: (_) => const DepartmentComparisonScreen());
      
      // Default case for unknown routes
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}