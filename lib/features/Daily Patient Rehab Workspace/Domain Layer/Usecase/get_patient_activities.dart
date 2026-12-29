import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/patient_activity_repository.dart';

import '../Entities/patient_activity_entity.dart';

class GetPatientActivities {
  final PatientActivityRepository repository;

  GetPatientActivities(this.repository);

  Stream<List<PatientActivityEntity>> call(String patientId) {
    return repository.getPatientActivities(patientId);
  }
}
