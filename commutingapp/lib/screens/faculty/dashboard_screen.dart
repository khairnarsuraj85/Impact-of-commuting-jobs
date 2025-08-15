// lib/screens/faculty/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/providers/performance_provider.dart';
import 'package:commutingapp/widgets/commute/commute_summary.dart';
import 'package:commutingapp/widgets/dashboard/stats_summary.dart';
import 'package:commutingapp/performance/performance_chart.dart';
import 'package:commutingapp/widgets/dashboard/sustainability_card.dart';

class FacultyDashboard extends StatefulWidget {
  const FacultyDashboard({super.key});

  @override
  State<FacultyDashboard> createState() => _FacultyDashboardState();
}

class _FacultyDashboardState extends State<FacultyDashboard> {
  int _currentIndex = 0;

  /// Handles navigation from the bottom navigation bar.
  void _onNavBarTapped(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        // Already on Dashboard, do nothing.
        break;
      case 1:
        Navigator.pushNamed(context, '/faculty/commutes');
        break;
      case 2:
        Navigator.pushNamed(context, '/faculty/performance');
        break;
      case 3:
        Navigator.pushNamed(context, '/faculty/profile');
        break;
    }
     // Reset index to 0 after navigation to keep Dashboard selected
    if (index != 0) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if(mounted) {
           setState(() {
             _currentIndex = 0;
           });
        }
      });
    }
  }
  
  /// Refreshes all relevant data for the dashboard.
  Future<void> _refreshData() async {
    await Future.wait([
      context.read<CommuteProvider>().fetchCommutes(),
      context.read<PerformanceProvider>().fetchPerformances(),
    ]);
  }


  @override
  Widget build(BuildContext context) {
    // Watch for changes in providers to rebuild the UI.
    final authProvider = context.watch<AuthProvider>();
    final commuteProvider = context.watch<CommuteProvider>();
    final performanceProvider = context.watch<PerformanceProvider>();

    // Calculate commute mode distribution.
    final commuteCounts = <String, int>{};
    for (var commute in commuteProvider.commutes) {
      commuteCounts[commute.mode] = (commuteCounts[commute.mode] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              // TODO: Implement notifications screen navigation.
            },
          ),
        ],
      ),
      body: (commuteProvider.isLoading || performanceProvider.isLoading) && commuteProvider.commutes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${authProvider.faculty?.name.split(' ')[0] ?? "User"}!',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    CommuteSummary(commuteCounts: commuteCounts),
                    const SizedBox(height: 20),
                    const StatsSummary(),
                    const SizedBox(height: 20),
                    const PerformanceChart(),
                    const SizedBox(height: 20),
                    const SustainabilityCard(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/faculty/log_commute'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavBarTapped,
        type: BottomNavigationBarType.fixed, // Fixed type for 4+ items
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
             activeIcon: Icon(Icons.map),
            label: 'My Commutes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_outlined),
            activeIcon: Icon(Icons.show_chart),
            label: 'Performance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}