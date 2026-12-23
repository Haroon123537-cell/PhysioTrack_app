import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

class UpdatePlanStatus {
  final RehabPlanRepository repository;

  UpdatePlanStatus({required this.repository});

  Future<void> call({required String planId, required String status}) {
    return repository.updatePlanStatus(planId: planId, status: status);
  }
}
