// lib/screens/admin/admin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart'; // <-- CORRECTED IMPORT
import 'package:commutingapp/models/commute_model.dart';
//import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/providers/admin_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/utils/date_utils.dart';
import 'package:commutingapp/widgets/admin/department_card.dart';
//import 'package:commutingapp/widgets/admin/faculty_list_item.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _selectedTimeframe = 'Last 30 Days';
  final List<String> _timeframes = ['Today', 'Last 7 Days', 'Last 30 Days', 'This Year'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Fetches dashboard data based on the selected timeframe.
  Future<void> _loadData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final dateRange = AppDateUtils.getDateRangeFromLabel(_selectedTimeframe);
    await adminProvider.loadDashboardData(dateRange: dateRange);
  }

  /// Handles timeframe selection change and triggers a data reload.
  void _onTimeframeChanged(String? newValue) {
    if (newValue != null && newValue != _selectedTimeframe) {
      setState(() {
        _selectedTimeframe = newValue;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final dashboardData = adminProvider.dashboardData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          _buildTimeframeSelector(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(dashboardData),
                    const SizedBox(height: 20),
                    _buildDepartmentSustainability(adminProvider.departments),
                    const SizedBox(height: 20),
                    _buildCommuteModeChart(
                        (dashboardData['commuteModeDistribution'] as Map<String, dynamic>?)
                                ?.cast<String, int>() ??
                            {}),
                    const SizedBox(height: 20),
                    _buildRecentActivities(
                        adminProvider.recentCommutes, adminProvider.recentPerformances),
                  ],
                ),
              ),
            ),
    );
  }

  /// Dropdown for selecting the dashboard's time-frame.
  Widget _buildTimeframeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: DropdownButton<String>(
        value: _selectedTimeframe,
        onChanged: _onTimeframeChanged,
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
        underline: const SizedBox(),
        items: _timeframes.map((value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value, style: const TextStyle(color: Colors.black)),
          );
        }).toList(),
      ),
    );
  }

  /// Builds the grid of summary statistic cards.
  Widget _buildSummaryCards(Map<String, dynamic> data) {
    return GridView(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildSummaryCard(
            title: 'Active Faculty',
            value: data['facultyCount']?.toString() ?? '0',
            icon: Icons.people,
            color: Colors.blue),
        _buildSummaryCard(
            title: 'Total Commutes',
            value: data['commutesCount']?.toString() ?? '0',
            icon: Icons.map,
            color: Colors.green),
        _buildSummaryCard(
            title: 'Avg. Performance',
            value: '${data['avgPerformance']?.toStringAsFixed(1) ?? '0'}%',
            icon: Icons.show_chart,
            color: Colors.orange),
        _buildSummaryCard(
            title: 'CO₂ Reduced',
            value: '${data['totalCarbonReduced']?.toStringAsFixed(1) ?? '0'} kg',
            icon: Icons.eco,
            color: Colors.teal),
      ],
    );
  }

  /// A reusable card widget for a single summary statistic.
  Widget _buildSummaryCard(
      {required String title,
      required String value,
      required IconData icon,
      required Color color}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(color: AppColors.lightText)),
          ],
        ),
      ),
    );
  }

  /// Builds the horizontal list of department sustainability cards.
  Widget _buildDepartmentSustainability(List<String> departments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Department Sustainability',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          child: departments.isEmpty
              ? const Center(child: Text('No department data available.'))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: departments.length,
                  itemBuilder: (context, index) {
                    return DepartmentCard(departmentName: departments[index]);
                  },
                ),
        ),
      ],
    );
  }

  /// Builds the pie chart for commute mode distribution using fl_chart.
  Widget _buildCommuteModeChart(Map<String, int> distribution) {
    if (distribution.isEmpty) return const SizedBox.shrink();

    final List<PieChartSectionData> sections =
        distribution.entries.map((entry) {
      final commute = Commute(
          id: '',
          facultyId: '',
          date: DateTime.now(),
          startLocation: '',
          endLocation: '',
          mode: entry.key,
          distance: 0,
          carbonFootprint: 0,
          cost: 0);
      return PieChartSectionData(
        color: commute.modeColor,
        value: entry.value.toDouble(),
        title: '${entry.value}',
        radius: 80,
        titleStyle: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Commute Mode Distribution',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the list of recent activities (commutes and performance logs).
  Widget _buildRecentActivities(
      List<Commute> recentCommutes, List<Performance> recentPerformances) {
    final activities = [...recentCommutes, ...recentPerformances];
    activities.sort((a, b) =>
        (b is Commute ? b.date : (b as Performance).date)
            .compareTo(a is Commute ? a.date : (a as Performance).date));

    if (activities.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Activity',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Card(
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length > 5 ? 5 : activities.length,
            itemBuilder: (context, index) {
              final item = activities[index];
              if (item is Commute) {
                return ListTile(
                  leading: Icon(item.modeIcon, color: item.modeColor),
                  title: Text('${item.mode} commute logged'),
                  subtitle: Text('${item.distance.toStringAsFixed(1)} km'),
                  trailing: Text(AppDateUtils.formatTimeAgo(item.date)),
                );
              }
              if (item is Performance) {
                return ListTile(
                  leading: Icon(Icons.assessment, color: item.performanceColor),
                  title: const Text('Performance record logged'),
                  subtitle: Text('Score: ${item.performanceScore.toStringAsFixed(1)}%'),
                  trailing: Text(AppDateUtils.formatTimeAgo(item.date)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}