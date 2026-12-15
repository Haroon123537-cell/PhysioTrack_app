class PhysioDashboardEntity {
  final String physiotherapistName;
  final int unreadNotificationCount;
  final int totalPatients;
  final int existingPatients;
  final int newPatients;
  final int activePlans;
  final double overallExerciseCompletion;

  const PhysioDashboardEntity({
    required this.physiotherapistName,
    required this.totalPatients,
    required this.existingPatients,
    required this.newPatients,
    required this.activePlans,
    required this.overallExerciseCompletion,
    this.unreadNotificationCount = 0,
  });
}

// Patient Information
class PatientEntity {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String gender;
  final int age;
  final String condition;
  final String status;
  final String? profileImageUrl;

  const PatientEntity({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.gender,
    required this.age,
    required this.condition,
    required this.status,
    this.profileImageUrl,
  });
}

// Patient Exercise and Pain Progress
class PatientProgressEntity {
  final String patientId;
  final int completedExercises;
  final int totalAssignedExercises;
  final double averagePainScore;
  final List<DailyPainRecord> dailyPainRecords;

  const PatientProgressEntity({
    required this.patientId,
    required this.completedExercises,
    required this.totalAssignedExercises,
    required this.averagePainScore,
    required this.dailyPainRecords,
  });

  double get completionPercentage {
    if (totalAssignedExercises == 0) return 0;

    return (completedExercises / totalAssignedExercises) * 100;
  }
}

// Daily Pain Record
class DailyPainRecord {
  final DateTime date;
  final double painScore;

  const DailyPainRecord({required this.date, required this.painScore});
}

// Assigned Rehabilitation Plan
class RehabilitationPlanEntity {
  final String id;
  final String patientId;
  final String planName;
  final String status;
  final DateTime assignedDate;
  final int exerciseCount;
  final int sets;
  final int reps;
  final String frequency;
  final String holdDuration;

  const RehabilitationPlanEntity({
    required this.id,
    required this.patientId,
    required this.planName,
    required this.status,
    required this.assignedDate,
    required this.exerciseCount,
    required this.sets,
    required this.reps,
    required this.frequency,
    required this.holdDuration,
  });
}

// Patient Exercise Activity
class ExerciseActivityEntity {
  final String id;
  final String patientId;
  final String exerciseName;
  final String status;
  final DateTime completedAt;
  final String difficulty;
  final int painScore;

  const ExerciseActivityEntity({
    required this.id,
    required this.patientId,
    required this.exerciseName,
    required this.status,
    required this.completedAt,
    required this.difficulty,
    required this.painScore,
  });
}
