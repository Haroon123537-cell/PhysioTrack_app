enum ExerciseDifficulty { easy, medium, hard }

class PatientActivityEntity {
  final String id;
  final String patientId;
  final String physiotherapistId;
  final String rehabPlanId;
  final String exerciseId;
  final String exerciseName;

  final bool isCompleted;
  final DateTime completedAt;

  final ExerciseDifficulty difficulty;
  final int painScore;

  const PatientActivityEntity({
    required this.id,
    required this.patientId,
    required this.physiotherapistId,
    required this.rehabPlanId,
    required this.exerciseId,
    required this.exerciseName,
    required this.isCompleted,
    required this.completedAt,
    required this.difficulty,
    required this.painScore,
  });
}
