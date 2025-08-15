// lib/screens/admin/department_comparison.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:commutingapp/providers/admin_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';

class DepartmentComparisonScreen extends StatefulWidget {
  const DepartmentComparisonScreen({super.key});

  @override
  State<DepartmentComparisonScreen> createState() =>
      _DepartmentComparisonScreenState();
}

class _DepartmentComparisonScreenState extends State<DepartmentComparisonScreen> {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final departments = adminProvider.departments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Comparison'),
      ),
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: departments.length,
              itemBuilder: (context, index) {
                final departmentName = departments[index];
                
                final deptStats = {
                  'sustainabilityScore': (70 + index * 5.5) % 100,
                  'avgPerformance': (80 - index * 3.5) % 100,
                  'commuteModes': {'Car': 10 - index, 'Bus': 5 + index, 'Bike': 2 + index},
                };

                return _buildDepartmentCard(departmentName, deptStats);
              },
            ),
    );
  }

  Widget _buildDepartmentCard(String name, Map<String, dynamic> stats) {
    final sustainabilityScore = stats['sustainabilityScore'] as double;
    final avgPerformance = stats['avgPerformance'] as double;
    final commuteModes = stats['commuteModes'] as Map<String, int>;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Performance vs. Sustainability', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200, // Increased height for a vertical chart
              child: _buildComparisonChart(sustainabilityScore, avgPerformance),
            ),
            const Divider(height: 32),
            const Text('Commute Mode Breakdown', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: commuteModes.entries.map((entry) {
                return Chip(
                  label: Text('${entry.key}: ${entry.value}'),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  labelStyle: const TextStyle(color: AppColors.primary),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a VERTICAL bar chart to compare scores using fl_chart.
  Widget _buildComparisonChart(double sustainability, double performance) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles( // X-axis labels (categories)
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                String text = '';
                if (value.toInt() == 0) text = 'Sustainability';
                if (value.toInt() == 1) text = 'Performance';
                
                // *** FIX: Pass the 'meta' parameter to the widget ***
                return SideTitleWidget(
                  space: 4,
                  meta: meta,
                  child: Text(text, style: const TextStyle(fontSize: 12)),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(reservedSize: 30, showTitles: true)), // Y-axis labels (values)
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        barGroups: [
          _makeBarGroupData(0, sustainability, AppColors.success),
          _makeBarGroupData(1, performance, Colors.orange),
        ],
        maxY: 100,
      ),
    );
  }

  /// Helper to create a BarChartGroupData for the vertical bar chart.
  BarChartGroupData _makeBarGroupData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 24,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
      showingTooltipIndicators: [],
    );
  }
}