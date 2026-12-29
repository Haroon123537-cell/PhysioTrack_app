import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/patient_activity_repository.dart';

import '../../Domain Layer/Entities/patient_activity_entity.dart';
import '../Data Sources/firestore_patient_activity_data_source.dart';
import '../Models/patient_activity_model.dart';

class PatientActivityRepositoryImpl implements PatientActivityRepository {
  final FirestorePatientActivityDataSource dataSource;

  PatientActivityRepositoryImpl({required this.dataSource});

  @override
  Future<void> submitPatientActivities(List<PatientActivityEntity> activities) {
    final models = activities.map((activity) {
      return PatientActivityModel(
        id: activity.id,
        patientId: activity.patientId,
        physiotherapistId: activity.physiotherapistId,
        rehabPlanId: activity.rehabPlanId,
        exerciseId: activity.exerciseId,
        exerciseName: activity.exerciseName,
        isCompleted: activity.isCompleted,
        completedAt: activity.completedAt,
        difficulty: activity.difficulty,
        painScore: activity.painScore,
      );
    }).toList();

    return dataSource.submitPatientActivities(models);
  }

  @override
  Stream<List<PatientActivityEntity>> getPatientActivities(String patientId) {
    return dataSource.getPatientActivities(patientId);
  }

  @override
  Stream<List<PatientActivityEntity>> getPhysiotherapistPatientActivities(
    String physiotherapistId,
  ) {
    return dataSource.getPhysiotherapistPatientActivities(physiotherapistId);
  }
}
