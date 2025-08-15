// lib/widgets/dashboard/commute_summary.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/models/commute_model.dart';

class CommuteSummary extends StatelessWidget {
  final Map<String, int> commuteCounts;

  const CommuteSummary({super.key, required this.commuteCounts});

  @override
  Widget build(BuildContext context) {
    // Filter out modes with zero commutes to keep the UI clean.
    final usedModes = commuteCounts.entries
        .where((entry) => entry.value > 0)
        .toList();

    // Sort modes for a consistent order, e.g., alphabetically.
    usedModes.sort((a, b) => a.key.compareTo(b.key));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Commute Modes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (usedModes.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Text(
                    'Log a commute to see your summary here.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              // Use a Wrap for a responsive layout of mode statistics.
              Wrap(
                spacing: 16.0,
                runSpacing: 12.0,
                children: usedModes.map((entry) {
                  // Create a dummy commute to access model helpers for icon and color.
                  final tempCommute = Commute(
                    id: '',
                    facultyId: '',
                    date: DateTime.now(),
                    startLocation: '',
                    endLocation: '',
                    mode: entry.key,
                    distance: 0,
                    carbonFootprint: 0,
                    cost: 0,
                  );

                  return _buildModeStat(
                    icon: tempCommute.modeIcon,
                    color: tempCommute.modeColor,
                    count: entry.value,
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  /// Builds a small visual element for a single transport mode statistic.
  Widget _buildModeStat({
    required IconData icon,
    required Color color,
    required int count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}