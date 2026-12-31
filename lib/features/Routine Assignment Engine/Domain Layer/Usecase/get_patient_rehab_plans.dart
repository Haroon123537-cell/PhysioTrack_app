import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Entities/rehab_plan.dart';

class GetPatientRehabPlans {
  final RehabPlanRepository repository;

  GetPatientRehabPlans({required this.repository});

  Stream<List<RehabPlan>> call({
    required String patientId,
    String? physiotherapistId,
  }) {
    return repository.getPatientRehabPlans(patientId, physiotherapistId);
  }
}
