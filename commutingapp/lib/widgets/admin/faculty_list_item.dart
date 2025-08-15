// lib/widgets/admin/faculty_list_item.dart
import 'package:flutter/material.dart';
import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/constants/app_colors.dart';

class FacultyListItem extends StatelessWidget {
  final Faculty faculty;
  final VoidCallback? onTap;

  const FacultyListItem({
    super.key,
    required this.faculty,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.2),
          foregroundColor: AppColors.primary,
          child: Text(
            faculty.initials,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          faculty.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text('${faculty.department} • ${faculty.role}'),
        trailing: onTap != null ? const Icon(Icons.chevron_right, color: AppColors.lightText) : null,
      ),
    );
  }
}