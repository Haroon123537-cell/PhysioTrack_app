import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/rehab_plan_repository.dart';

import '../Data Sources/firestore_rehab_plan_data_source.dart';
import '../Models/rehab_plan_model.dart';

class RehabPlanRepositoryImpl implements RehabPlanRepository {
  final FirestoreRehabPlanDataSource dataSource;

  RehabPlanRepositoryImpl({required this.dataSource});

  @override
  Future<String> assignRehabPlan(RehabPlan plan) {
    final planModel = RehabPlanModel.fromEntity(plan);

    return dataSource.assignRehabPlan(planModel);
  }

  @override
  @override
  Stream<List<RehabPlan>> getPatientRehabPlans(
    String patientId,
    String? physiotherapistId,
  ) {
    return dataSource
        .getPatientRehabPlans(patientId, physiotherapistId)
        .map((plans) => List<RehabPlan>.from(plans));
  }

  @override
  Stream<List<RehabPlan>> getPhysiotherapistRehabPlans(
    String physiotherapistId,
  ) {
    return dataSource
        .getPhysiotherapistRehabPlans(physiotherapistId)
        .map((plans) => List<RehabPlan>.from(plans));
  }

  @override
  Future<RehabPlan?> getRehabPlanById(String planId) {
    return dataSource.getRehabPlanById(planId);
  }

  @override
  Future<void> updateRehabPlan(RehabPlan plan) {
    final planModel = RehabPlanModel.fromEntity(plan);

    return dataSource.updateRehabPlan(planModel);
  }

  @override
  Future<void> updatePlanStatus({
    required String planId,
    required String status,
  }) {
    return dataSource.updatePlanStatus(planId: planId, status: status);
  }
}
