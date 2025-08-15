// lib/screens/faculty/log_commute_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/models/commute_model.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/widgets/commute/mode_selector.dart';
import 'package:commutingapp/widgets/common/input_field.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/utils/validators.dart';

class LogCommuteScreen extends StatefulWidget {
  const LogCommuteScreen({super.key});

  @override
  State<LogCommuteScreen> createState() => _LogCommuteScreenState();
}

class _LogCommuteScreenState extends State<LogCommuteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  final _distanceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _selectedMode = 'Car';
  bool _isLoading = false;
  Commute? _editingCommute;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to access arguments after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Commute) {
        setState(() {
          _editingCommute = args;
          _populateForm(_editingCommute!);
        });
      }
    });
  }

  /// Populates the form fields if a commute is being edited.
  void _populateForm(Commute commute) {
    _startController.text = commute.startLocation;
    _endController.text = commute.endLocation;
    _distanceController.text = commute.distance.toStringAsFixed(1);
    _selectedMode = commute.mode;
    _selectedDate = commute.date;
    _notesController.text = commute.notes ?? '';
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _distanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Shows a date picker to select the commute date.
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

  /// Calculates carbon footprint based on distance and mode.
  /// Emission factors are averages for India.
  double _calculateCarbonFootprint(double distance, String mode) {
    // Emissions in kg of CO₂ per km.
    const Map<String, double> emissions = {
      'Car': 0.12,
      'Bus': 0.08,
      'Train': 0.04,
      'Bike': 0.0,
      'Walk': 0.0,
    };
    return distance * (emissions[mode] ?? 0.0);
  }

  /// Calculates the cost of the commute.
  /// Costs are averages in INR per km.
  double _calculateCost(double distance, String mode) {
    // Costs in ₹ (INR) per km.
    const Map<String, double> costs = {
      'Car': 8.0,
      'Bus': 2.0,
      'Train': 1.5,
      'Bike': 0.0,
      'Walk': 0.0,
    };
    return distance * (costs[mode] ?? 0.0);
  }

  /// Validates and submits the form data to the CommuteProvider.
  Future<void> _submitCommute() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final distance = double.parse(_distanceController.text);
      final carbonFootprint = _calculateCarbonFootprint(distance, _selectedMode);
      final cost = _calculateCost(distance, _selectedMode);
      final commuteProvider = Provider.of<CommuteProvider>(context, listen: false);

      if (_editingCommute == null) {
        // Add a new commute
        await commuteProvider.addCommute(
          start: _startController.text,
          end: _endController.text,
          mode: _selectedMode,
          distance: distance,
          date: _selectedDate,
          carbonFootprint: carbonFootprint,
          cost: cost,
          notes: _notesController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commute logged successfully!')),
        );
      } else {
        // Update an existing commute
        await commuteProvider.updateCommute(
          commuteId: _editingCommute!.id,
          start: _startController.text,
          end: _endController.text,
          mode: _selectedMode,
          distance: distance,
          date: _selectedDate,
          carbonFootprint: carbonFootprint,
          cost: cost,
          notes: _notesController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commute updated successfully!')),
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
        title: Text(_editingCommute == null ? 'Log New Commute' : 'Edit Commute'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Route Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              InputField(
                controller: _startController,
                label: 'Start Location',
                icon: Icons.location_on,
                validator: (value) => Validators.validateRequired(
                    value, 'Please enter start location'),
              ),
              const SizedBox(height: 20),

              InputField(
                controller: _endController,
                label: 'End Location',
                icon: Icons.flag,
                validator: (value) => Validators.validateRequired(
                    value, 'Please enter end location'),
              ),
              const SizedBox(height: 20),

              const Text('Transport Mode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              ModeSelector(
                options: const ['Car', 'Bus', 'Bike', 'Walk', 'Train'],
                selected: _selectedMode,
                onChanged: (mode) => setState(() => _selectedMode = mode),
              ),
              const SizedBox(height: 20),

              InputField(
                controller: _distanceController,
                label: 'Distance (km)',
                icon: Icons.social_distance,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    Validators.validateNumber(value, 'Please enter valid distance'),
              ),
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
                  onPressed: _submitCommute,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(_editingCommute == null
                      ? 'Save Commute'
                      : 'Update Commute'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}