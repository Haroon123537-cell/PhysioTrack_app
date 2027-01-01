import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../Models/patient_activity_model.dart';

class FirestorePatientActivityDataSource {
  final FirebaseFirestore _firestore;

  FirestorePatientActivityDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _activities =>
      _firestore.collection('patient_activity');

  // Submit completed patient activities.
  Future<void> submitPatientActivities(
    List<PatientActivityModel> activities,
  ) async {
    final batch = _firestore.batch();

    for (final activity in activities) {
      final document = _activities.doc();

      batch.set(document, activity.toMap());
    }

    await batch.commit();
  }

  // Get a patient's activity history.
  Stream<List<PatientActivityModel>> getPatientActivities(String patientId) {
    final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

    if (physiotherapistId == null) {
      throw Exception('User is not authenticated.');
    }

    return _activities
        .where('patientId', isEqualTo: patientId)
        .where('physiotherapistId', isEqualTo: physiotherapistId)
        .snapshots()
        .map((snapshot) {
          final activities = snapshot.docs.map((doc) {
            return PatientActivityModel.fromMap(doc.id, doc.data());
          }).toList();

          activities.sort((a, b) => b.completedAt.compareTo(a.completedAt));

          return activities;
        });
  }

  // Get activities for a physiotherapist's patients.
  Stream<List<PatientActivityModel>> getPhysiotherapistPatientActivities(
    String physiotherapistId,
  ) {
    return _activities
        .where('physiotherapistId', isEqualTo: physiotherapistId)
        .snapshots()
        .map((snapshot) {
          final activities = snapshot.docs.map((doc) {
            return PatientActivityModel.fromMap(doc.id, doc.data());
          }).toList();

          activities.sort((a, b) => b.completedAt.compareTo(a.completedAt));

          return activities;
        });
  }
}
