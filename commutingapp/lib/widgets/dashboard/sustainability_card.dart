// lib/widgets/dashboard/sustainability_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';

class SustainabilityCard extends StatelessWidget {
  const SustainabilityCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the CommuteProvider for the list of commutes.
    final commutes = context.watch<CommuteProvider>().commutes;

    // --- Calculate Sustainability Score ---
    double score = 0;
    if (commutes.isNotEmpty) {
      final totalCarbon = commutes.fold(0.0, (sum, c) => sum + c.carbonFootprint);
      final totalDistance = commutes.fold(0.0, (sum, c) => sum + c.distance);

      if (totalDistance > 0) {
        final avgCarbonPerKm = totalCarbon / totalDistance;
        const carEmissionFactor = 0.12; // kg CO₂ per km for a standard car.

        // The score is 100 if the user is carbon-neutral (walk/bike) and 0 if their
        // average emissions are the same as or worse than a car.
        score = 100 * (1 - (avgCarbonPerKm / carEmissionFactor));
        score = score.clamp(0, 100); // Ensure score is between 0 and 100.
      } else {
        // If distance is 0, they are perfectly sustainable.
        score = 100;
      }
    }

    final scoreCategory = _getScoreCategory(score);
    final scoreColor = _getScoreColor(score);
    final suggestion = _getSuggestion(score);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // The score gauge
            SizedBox(
              width: 100,
              height: 100,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 8,
                    backgroundColor: scoreColor.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  ),
                  Center(
                    child: Text(
                      '${score.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: scoreColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // The text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sustainability Score',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your rating is $scoreCategory.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: scoreColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    suggestion,
                    style: const TextStyle(color: AppColors.lightText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Returns a qualitative category based on the score.
  String _getScoreCategory(double score) {
    if (score >= 90) return 'Excellent';
    if (score >= 70) return 'Good';
    if (score >= 50) return 'Average';
    return 'Needs Improvement';
  }

  /// Returns a color based on the score.
  Color _getScoreColor(double score) {
    if (score >= 90) return AppColors.success;
    if (score >= 70) return Colors.teal;
    if (score >= 50) return Colors.orange;
    return AppColors.error;
  }

  /// Returns a helpful tip based on the score.
  String _getSuggestion(double score) {
    if (score >= 90) return 'Amazing work! You are a true eco-warrior.';
    if (score >= 70) return 'Great job! You are making a positive impact.';
    if (score >= 50) return 'You\'re on the right track! Try biking once a week.';
    return 'Try public transport or biking to boost your score.';
  }
}