// lib/services/commute_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commutingapp/models/commute_model.dart';

class CommuteService {
  // ignore: unused_field
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _commutesCollection;

  CommuteService() : _commutesCollection = FirebaseFirestore.instance.collection('commutes');

  /// Fetches all commutes for a specific faculty member.
  Future<List<Commute>> fetchCommutes(String facultyId) async {
    try {
      final snapshot = await _commutesCollection
          .where('facultyId', isEqualTo: facultyId)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Commute.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      // In a real app, you might want to log this error.
      print('Error fetching commutes: $e');
      throw Exception('Failed to load commute history.');
    }
  }

  /// Adds a new commute document to Firestore.
  Future<void> addCommute(Map<String, dynamic> commuteData) async {
    try {
      await _commutesCollection.add(commuteData);
    } catch (e) {
      print('Error adding commute: $e');
      throw Exception('Failed to save commute.');
    }
  }

  /// Updates an existing commute document in Firestore.
  Future<void> updateCommute(String commuteId, Map<String, dynamic> commuteData) async {
    try {
      await _commutesCollection.doc(commuteId).update(commuteData);
    } catch (e) {
      print('Error updating commute: $e');
      throw Exception('Failed to update commute.');
    }
  }

  /// Deletes a commute document from Firestore.
  Future<void> deleteCommute(String commuteId) async {
    try {
      await _commutesCollection.doc(commuteId).delete();
    } catch (e) {
      print('Error deleting commute: $e');
      throw Exception('Failed to delete commute.');
    }
  }
}