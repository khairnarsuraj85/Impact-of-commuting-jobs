// lib/widgets/performance/performance_form.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/widgets/common/input_field.dart';
import 'package:commutingapp/performance/rating_slider.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/utils/validators.dart';
import 'package:commutingapp/widgets/common/app_button.dart';

class PerformanceForm extends StatefulWidget {
  final Performance? performanceToEdit;
  final Function(Map<String, dynamic> data) onSave;
  final bool isLoading;

  const PerformanceForm({
    super.key,
    this.performanceToEdit,
    required this.onSave,
    this.isLoading = false,
  });

  @override
  State<PerformanceForm> createState() => _PerformanceFormState();
}

class _PerformanceFormState extends State<PerformanceForm> {
  final _formKey = GlobalKey<FormState>();
  final _workHoursController = TextEditingController();
  final _missedClassesController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _performanceRating = 3;
  int _fatigueLevel = 3;
  int _stressRating = 3;

  @override
  void initState() {
    super.initState();
    if (widget.performanceToEdit != null) {
      _populateForm(widget.performanceToEdit!);
    }
  }

  @override
  void dispose() {
    _workHoursController.dispose();
    _missedClassesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateForm(Performance performance) {
    _workHoursController.text = performance.workHours.toString();
    _missedClassesController.text = performance.missedClasses?.toString() ?? '';
    _notesController.text = performance.notes ?? '';
    _selectedDate = performance.date;
    _performanceRating = performance.rating;
    _fatigueLevel = performance.fatigue;
    _stressRating = performance.stress;
  }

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

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final data = {
        'date': _selectedDate,
        'rating': _performanceRating,
        'fatigue': _fatigueLevel,
        'stress': _stressRating,
        'workHours': double.tryParse(_workHoursController.text) ?? 0.0,
        'missedClasses': int.tryParse(_missedClassesController.text),
        'notes': _notesController.text,
      };
      widget.onSave(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
            validator: (value) => Validators.validateNumber(value, 'Work Hours'),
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
          
          AppButton(
            text: widget.performanceToEdit == null ? 'Save Performance' : 'Update Performance',
            onPressed: _handleSave,
            isLoading: widget.isLoading,
          ),
        ],
      ),
    );
  }
}