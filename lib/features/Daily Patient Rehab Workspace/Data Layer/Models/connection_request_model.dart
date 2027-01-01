import 'package:cloud_firestore/cloud_firestore.dart';

class ConnectionRequestModel {
  final String id;
  final String patientId;
  final String physiotherapistId;
  final String condition;
  final String description;
  final String status;
  final DateTime createdAt;
  final DateTime? acceptedAt;

  const ConnectionRequestModel({
    required this.id,
    required this.patientId,
    required this.physiotherapistId,
    required this.condition,
    required this.status,
    required this.createdAt,
    required this.description,
    this.acceptedAt,
  });

  // Convert Firestore data into a model
  factory ConnectionRequestModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return ConnectionRequestModel(
      id: id,
      patientId: map['patientId'] ?? '',
      physiotherapistId: map['physiotherapistId'] ?? '',
      condition: map['condition'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      acceptedAt: map['acceptedAt'] is Timestamp
          ? (map['acceptedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert model into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'physiotherapistId': physiotherapistId,
      'condition': condition,
      'description': description,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
    };
  }
}
