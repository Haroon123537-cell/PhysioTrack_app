class RehabPlan {
  final String id;
  final String patientId;
  final String physiotherapistId;
  final String planName;
  final String duration;
  final String status;
  final DateTime? assignedAt;
  final DateTime? updatedAt;
  final List<PlanExercise> exercises;

  const RehabPlan({
    required this.id,
    required this.patientId,
    required this.physiotherapistId,
    required this.planName,
    required this.duration,
    required this.status,
    this.assignedAt,
    this.updatedAt,
    required this.exercises,
  });
}

class PlanExercise {
  final String exerciseId;
  final String name;
  final String instructions;
  final String videoUrl;
  final int sets;
  final int reps;
  final int holdDuration;
  final int frequencyPerWeek;
  final List<String> scheduledDays;

  const PlanExercise({
    required this.exerciseId,
    required this.name,
    required this.instructions,
    required this.videoUrl,
    required this.sets,
    required this.reps,
    required this.holdDuration,
    required this.frequencyPerWeek,
    required this.scheduledDays,
  });
}
