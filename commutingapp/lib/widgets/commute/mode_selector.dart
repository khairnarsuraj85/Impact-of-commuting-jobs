// lib/widgets/commute/mode_selector.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/constants/app_colors.dart';

class ModeSelector extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  const ModeSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Returns a color associated with the transport mode for UI consistency.
  Color _getModeColor(String mode) {
    switch (mode.toLowerCase()) {
      case 'car':
        return AppColors.error;
      case 'bus':
        return Colors.orange;
      case 'bike':
        return AppColors.success;
      case 'walk':
        return AppColors.primary;
      case 'train':
        return Colors.purple;
      default:
        return AppColors.lightText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: options.map((mode) {
        final isSelected = selected == mode;
        final color = _getModeColor(mode);

        return ChoiceChip(
          label: Text(mode),
          selected: isSelected,
          onSelected: (bool wasSelected) {
            if (wasSelected) {
              onChanged(mode);
            }
          },
          selectedColor: color.withOpacity(0.2),
          labelStyle: TextStyle(
            color: isSelected ? color : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          avatar: Icon(
            _getModeIcon(mode),
            size: 18,
            color: isSelected ? color : Colors.black54,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isSelected ? color : Colors.grey.shade300,
            ),
          ),
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        );
      }).toList(),
    );
  }

  /// Returns the appropriate icon based on the transport mode.
  IconData _getModeIcon(String mode) {
    switch (mode.toLowerCase()) {
      case 'car':
        return Icons.directions_car;
      case 'bus':
        return Icons.directions_bus;
      case 'bike':
        return Icons.pedal_bike;
      case 'walk':
        return Icons.directions_walk;
      case 'train':
        return Icons.train;
      default:
        return Icons.help_outline;
    }
  }
}