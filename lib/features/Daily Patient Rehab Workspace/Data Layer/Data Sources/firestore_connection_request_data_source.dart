import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/connection_request_model.dart';

class FirestoreConnectionRequestDataSource {
  final FirebaseFirestore _firestore;

  FirestoreConnectionRequestDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Save a connection request in Firestore
  Future<String> createConnectionRequest(ConnectionRequestModel request) async {
    final documentReference = await _firestore
        .collection('connectionRequests')
        .add(request.toMap());

    return documentReference.id;
  }

  // Listen to connection requests for a physiotherapist
  Stream<List<ConnectionRequestModel>> getPhysiotherapistRequests(
    String physiotherapistId,
  ) {
    return _firestore
        .collection('connectionRequests')
        .where('physiotherapistId', isEqualTo: physiotherapistId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ConnectionRequestModel.fromMap(doc.data(), id: doc.id);
          }).toList();
        });
  }

  Future<Map<String, dynamic>?> getPatientDetails(String patientId) async {
    final document = await _firestore.collection('users').doc(patientId).get();

    if (!document.exists) {
      return null;
    }

    return document.data();
  }

  // Update connection request status
  Future<void> updateConnectionRequestStatus({
    required String requestId,
    required String physiotherapistId,
    required String status,
  }) async {
    final requestRef = _firestore
        .collection('connectionRequests')
        .doc(requestId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(requestRef);

      if (!snapshot.exists) {
        throw Exception('Connection request not found.');
      }

      final data = snapshot.data()!;

      if (data['physiotherapistId'] != physiotherapistId) {
        throw Exception('You are not authorized to update this request.');
      }

      if (data['status'] != 'pending') {
        throw Exception('This request has already been processed.');
      }

      transaction.update(requestRef, {
        'status': status,
        if (status == 'accepted') 'acceptedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Listen to accepted patient requests
  Stream<List<ConnectionRequestModel>> getAcceptedPatients(
    String physiotherapistId,
  ) {
    return _firestore
        .collection('connectionRequests')
        .where('physiotherapistId', isEqualTo: physiotherapistId)
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ConnectionRequestModel.fromMap(doc.data(), id: doc.id);
          }).toList();
        });
  }

  // Remove an accepted patient connection
  Future<void> removePatient({
    required String requestId,
    required String physiotherapistId,
  }) async {
    final requestRef = _firestore
        .collection('connectionRequests')
        .doc(requestId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(requestRef);

      if (!snapshot.exists) {
        throw Exception('Connection request not found.');
      }

      final data = snapshot.data()!;

      if (data['physiotherapistId'] != physiotherapistId) {
        throw Exception('You are not authorized to remove this patient.');
      }

      if (data['status'] != 'accepted') {
        throw Exception('This patient is not currently connected.');
      }

      transaction.update(requestRef, {'status': 'removed'});
    });
  }

  // Delete a pending patient connection request
  Future<void> deleteConnectionRequest({
    required String requestId,
    required String physiotherapistId,
  }) async {
    final requestRef = _firestore
        .collection('connectionRequests')
        .doc(requestId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(requestRef);

      if (!snapshot.exists) {
        throw Exception('Connection request not found.');
      }

      final data = snapshot.data()!;

      if (data['physiotherapistId'] != physiotherapistId) {
        throw Exception('You are not authorized to delete this request.');
      }

      if (data['status'] != 'pending') {
        throw Exception('Only pending requests can be deleted.');
      }

      transaction.delete(requestRef);
    });
  }
}
