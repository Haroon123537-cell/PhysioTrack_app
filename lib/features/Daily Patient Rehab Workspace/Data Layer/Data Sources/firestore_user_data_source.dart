import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Data%20Layer/Models/user_model.dart';

class PhysiotherapistDataSource {
  final FirebaseFirestore firestore;

  PhysiotherapistDataSource({required this.firestore});

  // Fetch all verified physiotherapists
  Future<List<UserModel>> getPhysiotherapists() async {
    try {
      final snapshot = await firestore
          .collection('users')
          .where('role', isEqualTo: 'physiotherapist')
          .where('isEmailVerified', isEqualTo: true)
          .get();

      debugPrint('Physiotherapists found: ${snapshot.docs.length}');

      for (var doc in snapshot.docs) {
        debugPrint('Physiotherapist data: ${doc.data()}');
      }

      return snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data(), id: doc.id);
      }).toList();
    } catch (e, stackTrace) {
      debugPrint('Physiotherapist fetch error: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // Fetch a specific physiotherapist using their UID
  Future<UserModel?> getPhysiotherapistById(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return UserModel.fromMap(doc.data()!, id: doc.id);
    } catch (e, stackTrace) {
      debugPrint('Physiotherapist fetch error: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // Fetch a specific patient using their UID
  Future<UserModel?> getPatientById(String patientId) async {
    try {
      final doc = await firestore.collection('users').doc(patientId).get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return UserModel.fromMap(doc.data()!, id: doc.id);
    } catch (e, stackTrace) {
      debugPrint('Patient fetch error: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }
}
