// lib/screens/faculty/commutes_list_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/models/commute_model.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/widgets/commute/commute_list_item.dart';
import 'package:commutingapp/widgets/common/empty_state.dart';
import 'package:commutingapp/constants/app_colors.dart';

class CommutesListScreen extends StatefulWidget {
  const CommutesListScreen({super.key});

  @override
  State<CommutesListScreen> createState() => _CommutesListScreenState();
}

class _CommutesListScreenState extends State<CommutesListScreen> {
  String _selectedSort = 'Recent';
  DateTimeRange? _dateRange;
  // Note: 'Carbon' sort option was removed as 'CO₂ Reduced' is now a more complex calculation.
  final List<String> _sortOptions = ['Recent', 'Oldest', 'Distance'];

  @override
  void initState() {
    super.initState();
    // Use a post-frame callback to safely access the provider.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCommutes();
    });
  }

  /// Loads commutes from the provider and shows an error if one occurs.
  Future<void> _loadCommutes() async {
    try {
      await Provider.of<CommuteProvider>(context, listen: false).fetchCommutes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading commutes: ${e.toString()}")),
        );
      }
    }
  }

  /// Filters and sorts the provided list of commutes based on user selections.
  List<Commute> _filterAndSortCommutes(List<Commute> commutes) {
    List<Commute> filteredCommutes = List.from(commutes);

    // Apply date range filter
    if (_dateRange != null) {
      filteredCommutes = filteredCommutes.where((c) {
        final commuteDate = DateTime(c.date.year, c.date.month, c.date.day);
        return !commuteDate.isBefore(_dateRange!.start) && !commuteDate.isAfter(_dateRange!.end);
      }).toList();
    }

    // Apply sorting
    switch (_selectedSort) {
      case 'Recent':
        filteredCommutes.sort((a, b) => b.date.compareTo(a.date));
        break;
      case 'Oldest':
        filteredCommutes.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Distance':
        filteredCommutes.sort((a, b) => b.distance.compareTo(a.distance));
        break;
    }
    return filteredCommutes;
  }

  /// Calculates summary statistics based on the list of commutes.
  Map<String, double> _calculateStats(List<Commute> commutes) {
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
        totalCarbonReduced += (commute.distance * carEmissionFactor) - commute.carbonFootprint;
        totalSavings += (commute.distance * carCostFactor) - commute.cost;
      }
    }

    return {
      'distance': totalDistance,
      'carbonReduced': totalCarbonReduced,
      'savings': totalSavings,
    };
  }
  
  /// Displays a modal bottom sheet for filtering and sorting options.
  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        // Use StatefulBuilder to manage state within the modal.
        return StatefulBuilder(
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
                      onSelected: (selected) {
                        if (selected) {
                          setModalState(() => _selectedSort = option);
                        }
                      },
                    )).toList(),
                  ),
                  const SizedBox(height: 20),

                  const Text('Filter by Date Range', style: TextStyle(fontWeight: FontWeight.w500)),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_dateRange == null
                        ? 'Select Date Range'
                        : '${DateFormat.yMMMd().format(_dateRange!.start)} - ${DateFormat.yMMMd().format(_dateRange!.end)}'),
                    onPressed: () async {
                      final pickedRange = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        initialDateRange: _dateRange,
                      );
                      if (pickedRange != null) {
                        setModalState(() => _dateRange = pickedRange);
                      }
                    },
                  ),
                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedSort = 'Recent';
                              _dateRange = null;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                             setState(() {}); // Apply changes to the main screen state
                             Navigator.pop(context);
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Deletes a commute after user confirmation.
  Future<void> _deleteCommute(Commute commute) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Commute?'),
        content: const Text('Are you sure you want to delete this commute record? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Provider.of<CommuteProvider>(context, listen: false).deleteCommute(commute.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commute deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete commute: $e')),
        );
      }
    }
  }

  /// Navigates to the log screen to edit an existing commute.
  void _editCommute(Commute commute) {
    Navigator.pushNamed(context, '/faculty/log_commute', arguments: commute);
  }

  @override
  Widget build(BuildContext context) {
    final commuteProvider = Provider.of<CommuteProvider>(context);
    final filteredCommutes = _filterAndSortCommutes(commuteProvider.commutes);
    final stats = _calculateStats(filteredCommutes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Commutes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterModal(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats summary bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.primary.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('${filteredCommutes.length}', 'Trips'),
                _buildStatItem('${stats['distance']?.toStringAsFixed(1) ?? '0'} km', 'Distance'),
                _buildStatItem('${stats['carbonReduced']?.toStringAsFixed(1) ?? '0'} kg', 'CO₂ Reduced'),
                _buildStatItem('₹${stats['savings']?.toStringAsFixed(0) ?? '0'}', 'Savings'),
              ],
            ),
          ),
          Expanded(
            child: commuteProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredCommutes.isEmpty
                    ? EmptyState(
                        imagePath: 'assets/images/empty_commute.png',
                        title: 'No Commutes Found',
                        subtitle: 'Log your first commute or adjust your filters.',
                        buttonText: 'Log a Commute',
                        onPressed: () => Navigator.pushNamed(context, '/faculty/log_commute'),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadCommutes,
                        child: ListView.builder(
                          itemCount: filteredCommutes.length,
                          itemBuilder: (context, index) {
                            final commute = filteredCommutes[index];
                            return CommuteListItem(
                              commute: commute,
                              onDelete: () => _deleteCommute(commute),
                              onEdit: () => _editCommute(commute),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/faculty/log_commute'),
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