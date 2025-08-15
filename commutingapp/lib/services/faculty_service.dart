// lib/services/faculty_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commutingapp/models/faculty_model.dart';

class FacultyService {
  final CollectionReference _facultyCollection =
      FirebaseFirestore.instance.collection('faculty');

  /// Fetches a list of all faculty members from Firestore.
  Future<List<Faculty>> getAllFaculty() async {
    try {
      final snapshot = await _facultyCollection.get();
      return snapshot.docs
          .map((doc) => Faculty.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error fetching all faculty: $e');
      throw Exception('Failed to load faculty list.');
    }
  }

  /// Updates the role for a specific faculty member.
  Future<void> updateFacultyRole(String facultyId, String newRole) async {
    try {
      await _facultyCollection.doc(facultyId).update({'role': newRole});
    } catch (e) {
      print('Error updating faculty role: $e');
      throw Exception('Failed to update faculty role.');
    }
  }

  /// Toggles the admin status for a specific faculty member.
  Future<void> toggleAdminStatus(String facultyId, bool isAdmin) async {
    try {
      await _facultyCollection.doc(facultyId).update({'isAdmin': isAdmin});
    } catch (e) {
      print('Error toggling admin status: $e');
      throw Exception('Failed to update admin status.');
    }
  }

  /// Deletes a faculty member and all their associated data (commutes, performances)
  /// in a single atomic batch operation.
  Future<void> deleteFaculty(String facultyId) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      // 1. Mark faculty document for deletion
      final facultyDoc = _facultyCollection.doc(facultyId);
      batch.delete(facultyDoc);

      // 2. Find and mark associated commutes for deletion
      final commutesSnapshot = await FirebaseFirestore.instance
          .collection('commutes')
          .where('facultyId', isEqualTo: facultyId)
          .get();
      for (final doc in commutesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 3. Find and mark associated performances for deletion
      final performancesSnapshot = await FirebaseFirestore.instance
          .collection('performances')
          .where('facultyId', isEqualTo: facultyId)
          .get();
      for (final doc in performancesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 4. Commit all deletions at once.
      await batch.commit();
    } catch (e) {
      print('Error deleting faculty and their data: $e');
      throw Exception('Failed to delete faculty.');
    }
  }
}