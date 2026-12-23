import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Entities/rehab_plan.dart';

class UpdateRehabPlan {
  final RehabPlanRepository repository;

  UpdateRehabPlan({required this.repository});

  Future<void> call(RehabPlan plan) {
    return repository.updateRehabPlan(plan);
  }
}
