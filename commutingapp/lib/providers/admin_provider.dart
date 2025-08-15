// lib/providers/admin_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:commutingapp/models/commute_model.dart';
import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/services/admin_service.dart';

class AdminProvider with ChangeNotifier {
  final AdminService _adminService = AdminService();

  bool _isLoading = true;
  Map<String, dynamic> _dashboardData = {};
  List<String> _departments = [];
  List<Commute> _recentCommutes = [];
  List<Performance> _recentPerformances = [];
  List<Faculty> _allFaculty = [];

  // Public Getters
  bool get isLoading => _isLoading;
  Map<String, dynamic> get dashboardData => _dashboardData;
  List<String> get departments => _departments;
  List<Commute> get recentCommutes => _recentCommutes;
  List<Performance> get recentPerformances => _recentPerformances;
  List<Faculty> get allFaculty => _allFaculty; // <-- FIX: Add this getter

  /// Loads all data required for the admin dashboard for a given date range.
  Future<void> loadDashboardData({DateTimeRange? dateRange}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _adminService.getDashboardSummary(dateRange: dateRange),
        _adminService.getAllDepartments(),
        _adminService.getRecentCommutes(limit: 5),
        _adminService.getRecentPerformances(limit: 5),
        _adminService.getAllFaculty(),
      ]);

      _dashboardData = results[0] as Map<String, dynamic>;
      _departments = results[1] as List<String>;
      _recentCommutes = results[2] as List<Commute>;
      _recentPerformances = results[3] as List<Performance>;
      _allFaculty = results[4] as List<Faculty>;

    } catch (e) {
      if (kDebugMode) {
        print('Error loading admin dashboard data: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> getDepartmentalStats(String departmentName) {
    final departmentFaculty =
        _allFaculty.where((f) => f.department == departmentName).toList();
    final facultyCount = departmentFaculty.length;

    final departmentalCommuteData =
        (_dashboardData['departmentalCommutes'] as Map<String, dynamic>?) ?? {};
    final deptData = departmentalCommuteData[departmentName] as Map<String, dynamic>? ??
        {'totalCarbon': 0.0, 'totalDistance': 0.0};

    final totalCarbon = deptData['totalCarbon'];
    final totalDistance = deptData['totalDistance'];
    
    double score = 0;
    if (totalDistance > 0) {
      final avgCarbonPerKm = totalCarbon / totalDistance;
      const carEmissionFactor = 0.12;
      score = (100 * (1 - (avgCarbonPerKm / carEmissionFactor))).clamp(0, 100).toDouble();
    } else if (facultyCount > 0) {
        score = 100;
    }

    return {
      'facultyCount': facultyCount,
      'sustainabilityScore': score,
    };
  }
}