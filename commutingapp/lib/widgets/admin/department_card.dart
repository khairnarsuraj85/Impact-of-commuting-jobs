// lib/widgets/admin/department_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/admin_provider.dart'; // Assuming provider calculates the score
import 'package:commutingapp/constants/app_colors.dart';

class DepartmentCard extends StatelessWidget {
  final String departmentName;

  const DepartmentCard({super.key, required this.departmentName});

  Color _getScoreColor(double score) {
    if (score >= 85) return AppColors.success;
    if (score >= 70) return Colors.teal;
    if (score >= 50) return Colors.orange;
    return AppColors.error;
  }

  String _getScoreCategory(double score) {
    if (score >= 85) return 'Excellent';
    if (score >= 70) return 'Good';
    if (score >= 50) return 'Average';
    return 'Needs Imp.';
  }


  @override
  Widget build(BuildContext context) {
    // Note: In a real app, this data would be pre-calculated in the AdminProvider
    // and passed directly to this widget to keep it "dumb".
    // For simplicity here, we fetch it from the provider.
    final departmentData = context.select(
      (AdminProvider p) => p.getDepartmentalStats(departmentName)
    );
    final score = departmentData['sustainabilityScore'] ?? 0.0;
    final facultyCount = departmentData['facultyCount'] ?? 0;
    final color = _getScoreColor(score);

    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                departmentName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                   Icon(Icons.people, size: 16, color: AppColors.lightText),
                   const SizedBox(width: 4),
                   Text('$facultyCount Faculty', style: const TextStyle(color: AppColors.lightText)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getScoreCategory(score),
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${score.toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 6,
                    backgroundColor: color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}