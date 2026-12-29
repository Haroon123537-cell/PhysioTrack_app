import 'package:cloud_firestore/cloud_firestore.dart';

import '../../Domain Layer/Entities/rehab_plan.dart';

class RehabPlanModel extends RehabPlan {
  const RehabPlanModel({
    required super.id,
    required super.patientId,
    required super.physiotherapistId,
    required super.planName,
    required super.duration,
    required super.status,
    super.assignedAt,
    super.updatedAt,
    required super.exercises,
  });

  // Convert Firestore data into RehabPlanModel
  factory RehabPlanModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return RehabPlanModel(
      id: id,
      patientId: map['patientId'] as String,
      physiotherapistId: map['physiotherapistId'] as String,
      planName: map['planName'] as String,
      duration: map['duration'] as String,
      status: map['status'] as String,
      assignedAt: _parseDate(map['assignedAt']),
      updatedAt: _parseDate(map['updatedAt']),
      exercises: (map['exercises'] as List<dynamic>? ?? [])
          .map(
            (exercise) => PlanExerciseModel.fromMap(
              Map<String, dynamic>.from(exercise as Map),
            ),
          )
          .toList(),
    );
  }

  // Convert RehabPlan entity into RehabPlanModel
  factory RehabPlanModel.fromEntity(RehabPlan plan) {
    return RehabPlanModel(
      id: plan.id,
      patientId: plan.patientId,
      physiotherapistId: plan.physiotherapistId,
      planName: plan.planName,
      duration: plan.duration,
      status: plan.status,
      assignedAt: plan.assignedAt,
      updatedAt: plan.updatedAt,
      exercises: plan.exercises.map(PlanExerciseModel.fromEntity).toList(),
    );
  }

  // Convert RehabPlanModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'physiotherapistId': physiotherapistId,
      'planName': planName,
      'duration': duration,
      'status': status,
      'assignedAt': assignedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(assignedAt!),
      'updatedAt': FieldValue.serverTimestamp(),
      'exercises': exercises
          .map((exercise) => PlanExerciseModel.fromEntity(exercise).toMap())
          .toList(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}

// Model for an individual exercise inside a rehabilitation plan
class PlanExerciseModel extends PlanExercise {
  const PlanExerciseModel({
    required super.exerciseId,
    required super.name,
    required super.instructions,
    required super.videoUrl,
    required super.sets,
    required super.reps,
    required super.holdDuration,
    required super.frequencyPerWeek,
    required super.scheduledDays,
  });

  factory PlanExerciseModel.fromMap(Map<String, dynamic> map) {
    return PlanExerciseModel(
      exerciseId: map['exerciseId'] as String,
      name: map['name'] as String,
      instructions: map['instructions'] as String,
      videoUrl: map['videoUrl'] as String,
      sets: (map['sets'] as num).toInt(),
      reps: (map['reps'] as num).toInt(),
      holdDuration: (map['holdDuration'] as num).toInt(),
      frequencyPerWeek: (map['frequencyPerWeek'] as num).toInt(),
      scheduledDays: List<String>.from(map['scheduledDays'] ?? []),
    );
  }

  factory PlanExerciseModel.fromEntity(PlanExercise exercise) {
    return PlanExerciseModel(
      exerciseId: exercise.exerciseId,
      name: exercise.name,
      instructions: exercise.instructions,
      videoUrl: exercise.videoUrl,
      sets: exercise.sets,
      reps: exercise.reps,
      holdDuration: exercise.holdDuration,
      frequencyPerWeek: exercise.frequencyPerWeek,
      scheduledDays: exercise.scheduledDays,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'instructions': instructions,
      'videoUrl': videoUrl,
      'sets': sets,
      'reps': reps,
      'holdDuration': holdDuration,
      'frequencyPerWeek': frequencyPerWeek,
      'scheduledDays': scheduledDays,
    };
  }
}
