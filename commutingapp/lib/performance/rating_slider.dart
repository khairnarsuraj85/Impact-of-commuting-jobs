// lib/widgets/performance/rating_slider.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/constants/app_colors.dart';

class RatingSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final IconData icon;
  final Color color;

  const RatingSlider({
    super.key,
    required this.label,
    required this.value,
    this.min = 1,
    this.max = 5,
    required this.onChanged,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with icon, label, and current value
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        // The actual slider widget
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          // Divisions ensure the slider snaps to integer values.
          divisions: max - min,
          activeColor: color,
          inactiveColor: color.withOpacity(0.3),
          label: value.toString(),
          onChanged: (double newValue) => onChanged(newValue.toInt()),
        ),
        // Min and max labels for clarity
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(min.toString(), style: const TextStyle(color: AppColors.lightText)),
              Text(max.toString(), style: const TextStyle(color: AppColors.lightText)),
            ],
          ),
        ),
      ],
    );
  }
}