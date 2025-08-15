// lib/screens/faculty/performance_history_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/providers/performance_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/widgets/common/empty_state.dart';

class PerformanceHistoryScreen extends StatefulWidget {
  const PerformanceHistoryScreen({super.key});

  @override
  State<PerformanceHistoryScreen> createState() => _PerformanceHistoryScreenState();
}

class _PerformanceHistoryScreenState extends State<PerformanceHistoryScreen> {
  String _selectedSort = 'Recent';
  DateTimeRange? _dateRange;
  final List<String> _sortOptions = ['Recent', 'Oldest', 'Score', 'Work Hours'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPerformances();
    });
  }

  /// Loads performance data from the provider.
  Future<void> _loadPerformances() async {
    try {
      await Provider.of<PerformanceProvider>(context, listen: false).fetchPerformances();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading performance data: ${e.toString()}")),
        );
      }
    }
  }

  /// Filters and sorts the list of performances.
  List<Performance> _filterAndSortPerformances(List<Performance> performances) {
    List<Performance> filtered = List.from(performances);

    if (_dateRange != null) {
      filtered = filtered.where((p) {
        final perfDate = DateTime(p.date.year, p.date.month, p.date.day);
        return !perfDate.isBefore(_dateRange!.start) && !perfDate.isAfter(_dateRange!.end);
      }).toList();
    }

    switch (_selectedSort) {
      case 'Recent':
        filtered.sort((a, b) => b.date.compareTo(a.date));
        break;
      case 'Oldest':
        filtered.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Score':
        filtered.sort((a, b) => b.performanceScore.compareTo(a.performanceScore));
        break;
      case 'Work Hours':
        filtered.sort((a, b) => b.workHours.compareTo(a.workHours));
        break;
    }
    return filtered;
  }

  /// Calculates summary statistics for the displayed performances.
  Map<String, double> _calculateStats(List<Performance> performances) {
    if (performances.isEmpty) {
      return {'avgScore': 0.0, 'avgHours': 0.0, 'missed': 0.0};
    }
    double totalScore = performances.fold(0.0, (sum, p) => sum + p.performanceScore);
    double totalHours = performances.fold(0.0, (sum, p) => sum + p.workHours);
    int missedCount = performances.fold(0, (sum, p) => sum + (p.missedClasses ?? 0));

    return {
      'avgScore': totalScore / performances.length,
      'avgHours': totalHours / performances.length,
      'missed': missedCount.toDouble(),
    };
  }

  /// Shows a modal for filtering and sorting.
  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filter & Sort', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w500)),
                Wrap(
                  spacing: 8,
                  children: _sortOptions.map((option) => ChoiceChip(
                    label: Text(option),
                    selected: _selectedSort == option,
                    onSelected: (selected) => setModalState(() => _selectedSort = option),
                  )).toList(),
                ),
                const SizedBox(height: 20),
                const Text('Filter by Date Range', style: TextStyle(fontWeight: FontWeight.w500)),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_dateRange == null ? 'Select Date Range' : '${DateFormat.yMMMd().format(_dateRange!.start)} - ${DateFormat.yMMMd().format(_dateRange!.end)}'),
                  onPressed: () async {
                    final pickedRange = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime.now(), initialDateRange: _dateRange);
                    if (pickedRange != null) setModalState(() => _dateRange = pickedRange);
                  },
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => setModalState(() { _selectedSort = 'Recent'; _dateRange = null; }), child: const Text('Reset'))),
                    const SizedBox(width: 10),
                    Expanded(child: ElevatedButton(onPressed: () { setState(() {}); Navigator.pop(context); }, child: const Text('Apply'))),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Deletes a performance record after user confirmation.
  Future<void> _deletePerformance(Performance performance) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Record?'),
        content: const Text('Are you sure you want to delete this performance record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Provider.of<PerformanceProvider>(context, listen: false).deletePerformance(performance.id);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record deleted successfully')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete record: $e')));
      }
    }
  }

  /// Navigates to the log screen to edit a performance record.
  void _editPerformance(Performance performance) {
    Navigator.pushNamed(context, '/faculty/log_performance', arguments: performance);
  }

  @override
  Widget build(BuildContext context) {
    final performanceProvider = Provider.of<PerformanceProvider>(context);
    final filteredPerformances = _filterAndSortPerformances(performanceProvider.performances);
    final stats = _calculateStats(filteredPerformances);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance History'),
        actions: [IconButton(icon: const Icon(Icons.filter_list), onPressed: () => _showFilterModal(context))],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.primary.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('${filteredPerformances.length}', 'Entries'),
                _buildStatItem('${stats['avgScore']?.toStringAsFixed(1) ?? '0'}%', 'Avg Score'),
                _buildStatItem('${stats['avgHours']?.toStringAsFixed(1) ?? '0'}', 'Avg Hours'),
                _buildStatItem('${stats['missed']?.toStringAsFixed(0) ?? '0'}', 'Missed'),
              ],
            ),
          ),
          Expanded(
            child: performanceProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredPerformances.isEmpty
                    ? EmptyState(
                        imagePath: 'assets/images/empty_performance.png',
                        title: 'No Records Found',
                        subtitle: 'Log your performance or adjust your filters to see data here.',
                        buttonText: 'Log First Entry',
                        onPressed: () => Navigator.pushNamed(context, '/faculty/log_performance'),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadPerformances,
                        child: ListView.builder(
                          itemCount: filteredPerformances.length,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemBuilder: (context, index) {
                            final performance = filteredPerformances[index];
                            return _buildPerformanceCard(
                              performance,
                              onEdit: () => _editPerformance(performance),
                              onDelete: () => _deletePerformance(performance),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/faculty/log_performance'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.lightText)),
      ],
    );
  }
}

/// A card widget to display a single performance record.
Widget _buildPerformanceCard(Performance performance, {required VoidCallback onEdit, required VoidCallback onDelete}) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(performance.formattedDate, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: performance.performanceColor.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Text(performance.performanceCategory, style: TextStyle(color: performance.performanceColor, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetricChip(icon: Icons.work_outline, label: 'Rating: ${performance.rating}', color: AppColors.primary),
              _buildMetricChip(icon: Icons.battery_alert, label: 'Fatigue: ${performance.fatigue}', color: Colors.orange),
              _buildMetricChip(icon: Icons.sentiment_very_dissatisfied, label: 'Stress: ${performance.stress}', color: AppColors.error),
            ],
          ),
          const SizedBox(height: 10),
          if (performance.notes != null && performance.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Notes:', style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(performance.notes!, style: const TextStyle(color: AppColors.lightText)),
            const SizedBox(height: 8),
          ],
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.show_chart, color: AppColors.darkText, size: 20),
              const SizedBox(width: 8),
              Text('Score: ${performance.performanceScore.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.bold, color: performance.performanceColor, fontSize: 16)),
              const Spacer(),
              PopupMenuButton(
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// A small chip widget to display a metric with an icon.
Widget _buildMetricChip({required IconData icon, required String label, required Color color}) {
  return Chip(
    avatar: Icon(icon, size: 18, color: color),
    label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
    backgroundColor: color.withOpacity(0.1),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );
}