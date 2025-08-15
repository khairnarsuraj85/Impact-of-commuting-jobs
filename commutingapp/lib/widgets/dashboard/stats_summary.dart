// lib/widgets/dashboard/stats_summary.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/providers/performance_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';

class StatsSummary extends StatelessWidget {
  const StatsSummary({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch both providers for data changes.
    final commutes = context.watch<CommuteProvider>().commutes;
    final performances = context.watch<PerformanceProvider>().performances;

    // --- Perform Calculations ---

    // Baseline factors for a standard car commute in India.
    const carEmissionFactor = 0.12; // kg CO₂ per km
    const carCostFactor = 8.0;      // ₹ per km

    double totalDistance = 0;
    double totalCarbonReduced = 0;
    double totalSavings = 0;

    for (var commute in commutes) {
      totalDistance += commute.distance;
      // Calculate savings only for non-car commutes.
      if (commute.mode != 'Car') {
        totalCarbonReduced +=
            (commute.distance * carEmissionFactor) - commute.carbonFootprint;
        totalSavings += (commute.distance * carCostFactor) - commute.cost;
      }
    }

    // Calculate average performance score.
    double avgPerformance = 0;
    if (performances.isNotEmpty) {
      avgPerformance = performances.fold(0.0, (sum, p) => sum + p.performanceScore) /
          performances.length;
    }

    // --- Build UI ---

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5, // Adjust aspect ratio for better spacing
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatItem(
              icon: Icons.currency_rupee,
              color: AppColors.success,
              value: '₹${totalSavings.toStringAsFixed(0)}',
              label: 'Total Savings',
            ),
            _buildStatItem(
              icon: Icons.eco,
              color: Colors.teal,
              value: '${totalCarbonReduced.toStringAsFixed(1)} kg',
              label: 'CO₂ Reduced',
            ),
            _buildStatItem(
              icon: Icons.map,
              color: Colors.blue,
              value: '${totalDistance.toStringAsFixed(1)} km',
              label: 'Total Distance',
            ),
            _buildStatItem(
              icon: Icons.show_chart,
              color: Colors.orange,
              value: '${avgPerformance.toStringAsFixed(1)}%',
              label: 'Avg. Performance',
            ),
          ],
        ),
      ),
    );
  }

  /// A reusable widget for displaying a single statistic.
  Widget _buildStatItem({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                label,
                style: const TextStyle(color: AppColors.lightText),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}