import '../Entities/patient_activity_entity.dart';

abstract class PatientActivityRepository {
  // Submit completed exercise activities.
  Future<void> submitPatientActivities(List<PatientActivityEntity> activities);

  // Get a patient's activity history.
  Stream<List<PatientActivityEntity>> getPatientActivities(String patientId);

  // Get activities of patients assigned to a physiotherapist.
  Stream<List<PatientActivityEntity>> getPhysiotherapistPatientActivities(
    String physiotherapistId,
  );
}
