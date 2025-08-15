// lib/services/carbon_calculator.dart

class CarbonCalculator {
  // Emission factors in kilograms (kg) of CO₂ per kilometer.
  // These are simplified averages for India.
  static const Map<String, double> _emissionFactors = {
    'Car': 0.12,
    'Bus': 0.08,
    'Train': 0.04,
    'Bike': 0.0,
    'Walk': 0.0,
  };

  /// Calculates the carbon footprint for a given commute.
  ///
  /// [distanceKm] is the travel distance in kilometers.
  /// [mode] is the transport mode (e.g., 'Car', 'Bus').
  /// Returns the total carbon footprint in kilograms (kg) of CO₂.
  static double calculateFootprint({
    required double distanceKm,
    required String mode,
  }) {
    final factor = _emissionFactors[mode] ?? 0.0;
    return distanceKm * factor;
  }

  /// Public getter for the car emission factor, useful for calculating savings.
  static double get carEmissionFactor => _emissionFactors['Car'] ?? 0.12;
}