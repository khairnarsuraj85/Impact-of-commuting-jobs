// lib/services/admin_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/models/commute_model.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/services/commute_service.dart';
import 'package:commutingapp/services/faculty_service.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Service dependencies for a clean architecture
  final FacultyService _facultyService = FacultyService();
  final CommuteService _commuteService = CommuteService();

  /// Fetches a list of all faculty members by delegating to FacultyService.
  Future<List<Faculty>> getAllFaculty() async {
    return _facultyService.getAllFaculty();
  }

  /// Fetches a unique list of all department names.
  Future<List<String>> getAllDepartments() async {
    final facultyList = await _facultyService.getAllFaculty();
    return facultyList.map((f) => f.department).toSet().toList();
  }

  /// Fetches the most recent commute logs.
  Future<List<Commute>> getRecentCommutes({int limit = 5}) async {
    // This logic could be moved to CommuteService if needed
    final allCommutes = await _commuteService.fetchCommutes(''); // Assuming '' fetches all
    allCommutes.sort((a, b) => b.date.compareTo(a.date));
    return allCommutes.take(limit).toList();
  }

  /// Fetches the most recent performance records directly from Firestore.
  Future<List<Performance>> getRecentPerformances({int limit = 5}) async {
    final snapshot = await _firestore
        .collection('performances')
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => Performance.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Fetches and computes all summary data for the admin dashboard.
  Future<Map<String, dynamic>> getDashboardSummary({DateTimeRange? dateRange}) async {
    const carEmissionFactor = 0.12; // kg CO₂ per km
    
    // Fetch performances directly from Firestore
    Query performanceQuery = _firestore.collection('performances');
    if (dateRange != null) {
      performanceQuery = performanceQuery
          .where('date', isGreaterThanOrEqualTo: dateRange.start)
          .where('date', isLessThanOrEqualTo: dateRange.end);
    }

    // EFFICIENCY: Fetch all data in parallel.
    final results = await Future.wait([
      _commuteService.fetchCommutes(''), // Assuming '' fetches all commutes
      performanceQuery.get(),
      _facultyService.getAllFaculty(),
    ]);

    final allCommutes = results[0] as List<Commute>;
    final performanceDocs = (results[1] as QuerySnapshot).docs;
    final allFaculty = results[2] as List<Faculty>;

    // Filter commutes by date range in-memory if a range is provided
    final commutes = dateRange == null
        ? allCommutes
        : allCommutes
            .where((c) =>
                !c.date.isBefore(dateRange.start) && !c.date.isAfter(dateRange.end))
            .toList();

    final performances = performanceDocs
        .map((doc) => Performance.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    // --- Perform Aggregations (In-memory processing is fast) ---
    double totalCarbonReduced = 0;
    final commuteModeDistribution = <String, int>{};
    final departmentalCommutes = <String, Map<String, double>>{};

    final facultyMap = {for (var f in allFaculty) f.id: f};

    for (final commute in commutes) {
      commuteModeDistribution[commute.mode] =
          (commuteModeDistribution[commute.mode] ?? 0) + 1;

      if (commute.mode != 'Car') {
        totalCarbonReduced +=
            (commute.distance * carEmissionFactor) - commute.carbonFootprint;
      }

      final facultyMember = facultyMap[commute.facultyId];
      if (facultyMember != null) {
        final department = facultyMember.department;
        departmentalCommutes.putIfAbsent(
            department, () => {'totalCarbon': 0.0, 'totalDistance': 0.0});
        departmentalCommutes[department]!['totalCarbon'] =
            (departmentalCommutes[department]!['totalCarbon'] ?? 0) +
                commute.carbonFootprint;
        departmentalCommutes[department]!['totalDistance'] =
            (departmentalCommutes[department]!['totalDistance'] ?? 0) +
                commute.distance;
      }
    }

    double avgPerformance = 0;
    if (performances.isNotEmpty) {
      avgPerformance = performances
              .fold(0.0, (sum, p) => sum + p.performanceScore) /
          performances.length;
    }

    return {
      'facultyCount': allFaculty.length,
      'commutesCount': commutes.length,
      'avgPerformance': avgPerformance,
      'totalCarbonReduced': totalCarbonReduced,
      'commuteModeDistribution': commuteModeDistribution,
      'departmentalCommutes': departmentalCommutes,
    };
  }
}