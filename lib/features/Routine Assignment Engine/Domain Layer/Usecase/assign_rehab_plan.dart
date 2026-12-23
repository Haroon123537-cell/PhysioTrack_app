import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Entities/rehab_plan.dart';

class AssignRehabPlan {
  final RehabPlanRepository repository;

  AssignRehabPlan({required this.repository});

  Future<String> call(RehabPlan plan) {
    return repository.assignRehabPlan(plan);
  }
}
