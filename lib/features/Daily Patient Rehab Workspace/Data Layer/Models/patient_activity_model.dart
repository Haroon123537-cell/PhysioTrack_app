import 'package:cloud_firestore/cloud_firestore.dart';

import '../../Domain Layer/Entities/patient_activity_entity.dart';

class PatientActivityModel extends PatientActivityEntity {
  const PatientActivityModel({
    required super.id,
    required super.patientId,
    required super.physiotherapistId,
    required super.rehabPlanId,
    required super.exerciseId,
    required super.exerciseName,
    required super.isCompleted,
    required super.completedAt,
    required super.difficulty,
    required super.painScore,
  });

  // Convert Firestore document into PatientActivityModel.
  factory PatientActivityModel.fromMap(String id, Map<String, dynamic> map) {
    return PatientActivityModel(
      id: id,
      patientId: map['patientId'] ?? '',
      physiotherapistId: map['physiotherapistId'] ?? '',
      rehabPlanId: map['rehabPlanId'] ?? '',
      exerciseId: map['exerciseId'] ?? '',
      exerciseName: map['exerciseName'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      completedAt: map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : DateTime.now(),
      difficulty: ExerciseDifficulty.values.firstWhere(
        (value) => value.name == map['difficulty'],
        orElse: () => ExerciseDifficulty.easy,
      ),
      painScore: map['painScore'] ?? 0,
    );
  }

  // Convert PatientActivityModel into Firestore document.
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'physiotherapistId': physiotherapistId,
      'rehabPlanId': rehabPlanId,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'isCompleted': isCompleted,
      'completedAt': Timestamp.fromDate(completedAt),
      'difficulty': difficulty.name,
      'painScore': painScore,
    };
  }
}
