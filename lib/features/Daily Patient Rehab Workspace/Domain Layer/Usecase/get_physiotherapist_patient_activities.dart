import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/patient_activity_repository.dart';

import '../Entities/patient_activity_entity.dart';

class GetPhysiotherapistPatientActivities {
  final PatientActivityRepository repository;

  GetPhysiotherapistPatientActivities(this.repository);

  Stream<List<PatientActivityEntity>> call(String physiotherapistId) {
    return repository.getPhysiotherapistPatientActivities(physiotherapistId);
  }
}
