// lib/screens/admin/faculty_management.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/providers/admin_provider.dart';
import 'package:commutingapp/widgets/admin/faculty_list_item.dart';
//import 'package:commutingapp/constants/app_colors.dart';

class FacultyManagementScreen extends StatefulWidget {
  const FacultyManagementScreen({super.key});

  @override
  State<FacultyManagementScreen> createState() => _FacultyManagementScreenState();
}

class _FacultyManagementScreenState extends State<FacultyManagementScreen> {
  final _searchController = TextEditingController();
  List<Faculty> _filteredFaculty = [];

  @override
  void initState() {
    super.initState();
    // Use a post-frame callback to safely access the provider and initialize the list.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final allFaculty = Provider.of<AdminProvider>(context, listen: false).allFaculty;
      setState(() {
        _filteredFaculty = allFaculty;
      });
    });
    _searchController.addListener(_filterFaculty);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterFaculty);
    _searchController.dispose();
    super.dispose();
  }

  /// Filters the faculty list based on the search query.
  void _filterFaculty() {
    final allFaculty = Provider.of<AdminProvider>(context, listen: false).allFaculty;
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredFaculty = allFaculty);
    } else {
      setState(() {
        _filteredFaculty = allFaculty.where((faculty) {
          return faculty.name.toLowerCase().contains(query) ||
                 faculty.department.toLowerCase().contains(query);
        }).toList();
      });
    }
  }

  /// Placeholder for the tap action on a faculty member.
  void _onFacultyTap(Faculty faculty) {
    // TODO: Implement a detail dialog or navigate to an edit screen.
    // This dialog would allow editing roles, toggling admin status, or deleting the user.
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(faculty.name),
        content: Text('Management actions for this user would appear here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Faculty Management'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by name or department...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          // Faculty List
          Expanded(
            child: adminProvider.isLoading && _filteredFaculty.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _filteredFaculty.isEmpty
                    ? const Center(child: Text('No faculty members found.'))
                    : ListView.builder(
                        itemCount: _filteredFaculty.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemBuilder: (context, index) {
                          final faculty = _filteredFaculty[index];
                          return FacultyListItem(
                            faculty: faculty,
                            onTap: () => _onFacultyTap(faculty),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}