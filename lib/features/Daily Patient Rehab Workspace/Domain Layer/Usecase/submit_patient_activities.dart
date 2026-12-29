import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/patient_activity_repository.dart';

import '../Entities/patient_activity_entity.dart';

class SubmitPatientActivities {
  final PatientActivityRepository repository;

  SubmitPatientActivities(this.repository);

  Future<void> call(List<PatientActivityEntity> activities) {
    return repository.submitPatientActivities(activities);
  }
}
