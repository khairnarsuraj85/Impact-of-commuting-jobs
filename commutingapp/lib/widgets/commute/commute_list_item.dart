// lib/widgets/commute/commute_list_item.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/models/commute_model.dart';
import 'package:commutingapp/constants/app_colors.dart';

class CommuteListItem extends StatelessWidget {
  final Commute commute;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const CommuteListItem({
    super.key,
    required this.commute,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: commute.modeColor.withOpacity(0.15),
          child: Icon(commute.modeIcon, color: commute.modeColor),
        ),
        title: Text(
          commute.formattedDate,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${commute.startLocation} → ${commute.endLocation}'),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildStatChip(
                    Icons.directions_walk, commute.distanceString),
                const SizedBox(width: 8),
                _buildStatChip(
                    Icons.eco, commute.carbonFootprintString),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit, size: 20),
                title: Text('Edit'),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red, size: 20),
                title: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A small, reusable chip for displaying stats like distance and CO₂.
  Widget _buildStatChip(IconData icon, String text) {
    return Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: Colors.grey.shade100,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      avatar: Icon(icon, size: 16, color: AppColors.lightText),
      label: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}