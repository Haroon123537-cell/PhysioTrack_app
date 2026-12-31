import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../Models/rehab_plan_model.dart';

class FirestoreRehabPlanDataSource {
  final FirebaseFirestore _firestore;

  FirestoreRehabPlanDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Assign a new rehabilitation plan to a patient
  Future<String> assignRehabPlan(RehabPlanModel plan) async {
    final documentReference = _firestore.collection('rehabPlans').doc();

    final planData = plan.toMap();

    await documentReference.set({
      ...planData,
      'assignedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return documentReference.id;
  }

  // Get rehabilitation plans assigned to a patient
  Stream<List<RehabPlanModel>> getPatientRehabPlans(
    String patientId,
    String? physiotherapistId,
  ) {
    debugPrint('FETCHING PATIENT: $patientId');
    debugPrint('FETCHING PHYSIOTHERAPIST: $physiotherapistId');
    Query<Map<String, dynamic>> query = _firestore
        .collection('rehabPlans')
        .where('patientId', isEqualTo: patientId);

    if (physiotherapistId != null) {
      query = query.where('physiotherapistId', isEqualTo: physiotherapistId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => RehabPlanModel.fromMap(doc.data(), id: doc.id))
          .toList();
    });
  }

  // Get rehabilitation plans assigned by a physiotherapist
  Stream<List<RehabPlanModel>> getPhysiotherapistRehabPlans(
    String physiotherapistId,
  ) {
    return _firestore
        .collection('rehabPlans')
        .where('physiotherapistId', isEqualTo: physiotherapistId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return RehabPlanModel.fromMap(doc.data(), id: doc.id);
          }).toList();
        });
  }

  // Get a specific rehabilitation plan
  Future<RehabPlanModel?> getRehabPlanById(String planId) async {
    final document = await _firestore
        .collection('rehabPlans')
        .doc(planId)
        .get();

    if (!document.exists) {
      return null;
    }

    return RehabPlanModel.fromMap(document.data()!, id: document.id);
  }

  // Update an existing rehabilitation plan
  Future<void> updateRehabPlan(RehabPlanModel plan) async {
    await _firestore.collection('rehabPlans').doc(plan.id).update({
      'planName': plan.planName,
      'duration': plan.duration,
      'status': plan.status,
      'exercises': plan.exercises
          .map(
            (exercise) => {
              'exerciseId': exercise.exerciseId,
              'name': exercise.name,
              'instructions': exercise.instructions,
              'videoUrl': exercise.videoUrl,
              'sets': exercise.sets,
              'reps': exercise.reps,
              'holdDuration': exercise.holdDuration,
              'frequencyPerWeek': exercise.frequencyPerWeek,
              'scheduledDays': exercise.scheduledDays,
            },
          )
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update rehabilitation plan status
  Future<void> updatePlanStatus({
    required String planId,
    required String status,
  }) async {
    await _firestore.collection('rehabPlans').doc(planId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
