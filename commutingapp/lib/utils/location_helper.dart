// lib/utils/location_helper.dart

// --- Dependencies Required ---
// Add the following to your pubspec.yaml:
// dependencies:
//   geolocator: ^12.0.0
//   geocoding: ^3.0.0

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationHelper {
  /// Fetches the current geographic position of the device.
  ///
  /// This function handles the process of checking and requesting location permissions.
  /// Throws an exception if permissions are denied or the service is disabled.
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      throw Exception(
          'Location permissions are permanently denied; we cannot request permissions.');
    }

    // When we reach here, permissions are granted, and we can get the position.
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Converts the current GPS position into a human-readable address.
  ///
  /// Returns a formatted address string (e.g., "Street, City").
  /// Returns an error message if the address cannot be found.
  static Future<String> getCurrentAddress() async {
    try {
      final position = await getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        // Construct a simple, readable address string.
        return '${placemark.street}, ${placemark.locality}';
      }
      return "No address found for current location.";
    } catch (e) {
      return "Could not get address: ${e.toString()}";
    }
  }
}