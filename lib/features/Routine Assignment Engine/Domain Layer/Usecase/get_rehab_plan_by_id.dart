import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Entities/rehab_plan.dart';

class GetRehabPlanById {
  final RehabPlanRepository repository;

  GetRehabPlanById({required this.repository});

  Future<RehabPlan?> call(String planId) {
    return repository.getRehabPlanById(planId);
  }
}
