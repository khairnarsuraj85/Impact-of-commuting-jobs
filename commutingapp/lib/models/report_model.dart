// lib/models/report_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Report {
  final String id;
  final String generatedBy; // Name of the admin who generated the report
  final DateTime dateGenerated;
  final String reportType; // e.g., 'Sustainability', 'Performance'
  final String pdfPath;    // Local path to the generated PDF file
  final String csvPath;    // Local path to the generated CSV file

  Report({
    required this.id,
    required this.generatedBy,
    required this.dateGenerated,
    required this.reportType,
    required this.pdfPath,
    required this.csvPath,
  });

  /// Creates a Report instance from a Firestore document.
  factory Report.fromMap(Map<String, dynamic> data, String id) {
    return Report(
      id: id,
      generatedBy: data['generatedBy'] ?? 'Unknown',
      dateGenerated: (data['dateGenerated'] as Timestamp).toDate(),
      reportType: data['reportType'] ?? '',
      pdfPath: data['pdfPath'] ?? '',
      csvPath: data['csvPath'] ?? '',
    );
  }

  /// Converts the Report instance to a map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'generatedBy': generatedBy,
      'dateGenerated': Timestamp.fromDate(dateGenerated),
      'reportType': reportType,
      'pdfPath': pdfPath,
      'csvPath': csvPath,
    };
  }

  /// Returns the generation date formatted as a string.
  String get formattedDate {
    return DateFormat('d MMM yyyy, hh:mm a').format(dateGenerated);
  }
}