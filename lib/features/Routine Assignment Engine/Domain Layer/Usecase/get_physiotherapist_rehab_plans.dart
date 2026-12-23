import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Entities/rehab_plan.dart';

class GetPhysiotherapistRehabPlans {
  final RehabPlanRepository repository;

  GetPhysiotherapistRehabPlans({required this.repository});

  Stream<List<RehabPlan>> call(String physiotherapistId) {
    return repository.getPhysiotherapistRehabPlans(physiotherapistId);
  }
}
