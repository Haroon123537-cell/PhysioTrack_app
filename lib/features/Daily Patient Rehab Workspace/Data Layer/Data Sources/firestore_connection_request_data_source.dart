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
}
