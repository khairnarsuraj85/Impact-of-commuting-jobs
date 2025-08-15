// lib/screens/faculty/log_performance_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/providers/performance_provider.dart';
import 'package:commutingapp/widgets/common/input_field.dart';
import 'package:commutingapp/performance/rating_slider.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/utils/validators.dart';

class LogPerformanceScreen extends StatefulWidget {
  const LogPerformanceScreen({super.key});

  @override
  State<LogPerformanceScreen> createState() => _LogPerformanceScreenState();
}

class _LogPerformanceScreenState extends State<LogPerformanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _workHoursController = TextEditingController();
  final _missedClassesController = TextEditingController();
  final _notesController = TextEditingController();

  // Form state variables
  DateTime _selectedDate = DateTime.now();
  int _performanceRating = 3;
  int _fatigueLevel = 3;
  int _stressRating = 3;
  bool _isLoading = false;
  Performance? _editingPerformance;

  @override
  void initState() {
    super.initState();
    // Fetch arguments after the first frame build to populate the form for editing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Performance) {
        setState(() {
          _editingPerformance = args;
          _populateForm(_editingPerformance!);
        });
      }
    });
  }

  /// Populates the form with data from an existing Performance object for editing.
  void _populateForm(Performance performance) {
    _performanceRating = performance.rating;
    _fatigueLevel = performance.fatigue;
    _stressRating = performance.stress;
    _workHoursController.text = performance.workHours.toString();
    _missedClassesController.text = performance.missedClasses?.toString() ?? '';
    _notesController.text = performance.notes ?? '';
    _selectedDate = performance.date;
  }

  @override
  void dispose() {
    _workHoursController.dispose();
    _missedClassesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Displays a date picker to allow the user to select a date.
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Validates the form and submits the data to the PerformanceProvider.
  Future<void> _submitPerformance() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final workHours = double.parse(_workHoursController.text);
      final missedClasses = _missedClassesController.text.isNotEmpty
          ? int.tryParse(_missedClassesController.text)
          : null;

      final performanceProvider = Provider.of<PerformanceProvider>(context, listen: false);

      if (_editingPerformance == null) {
        // Add a new performance record
        await performanceProvider.addPerformance(
          rating: _performanceRating,
          fatigue: _fatigueLevel,
          stress: _stressRating,
          workHours: workHours,
          date: _selectedDate,
          missedClasses: missedClasses,
          notes: _notesController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Performance logged successfully!')),
        );
      } else {
        // Update an existing performance record
        await performanceProvider.updatePerformance(
          performanceId: _editingPerformance!.id,
          rating: _performanceRating,
          fatigue: _fatigueLevel,
          stress: _stressRating,
          workHours: workHours,
          date: _selectedDate,
          missedClasses: missedClasses,
          notes: _notesController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Performance updated successfully!')),
        );
      }
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editingPerformance == null ? 'Log Performance' : 'Edit Performance'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Performance Metrics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              
              const Text('Date',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today, color: AppColors.primary),
                title: Text(DateFormat.yMMMd().format(_selectedDate)),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 20),

              RatingSlider(
                label: 'Performance Rating',
                value: _performanceRating,
                onChanged: (value) => setState(() => _performanceRating = value),
                icon: Icons.work_outline,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),

              RatingSlider(
                label: 'Fatigue Level',
                value: _fatigueLevel,
                onChanged: (value) => setState(() => _fatigueLevel = value),
                icon: Icons.battery_alert,
                color: Colors.orange,
              ),
              const SizedBox(height: 20),

              RatingSlider(
                label: 'Stress Rating',
                value: _stressRating,
                onChanged: (value) => setState(() => _stressRating = value),
                icon: Icons.sentiment_very_dissatisfied,
                color: AppColors.error,
              ),
              const SizedBox(height: 20),

              InputField(
                controller: _workHoursController,
                label: 'Work Hours',
                icon: Icons.timer,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    Validators.validateNumber(value, 'Please enter valid hours'),
              ),
              const SizedBox(height: 20),

              InputField(
                controller: _missedClassesController,
                label: 'Missed Classes/Meetings (optional)',
                icon: Icons.event_busy,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              InputField(
                controller: _notesController,
                label: 'Notes (optional)',
                icon: Icons.note,
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _submitPerformance,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(_editingPerformance == null
                      ? 'Save Performance'
                      : 'Update Performance'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}