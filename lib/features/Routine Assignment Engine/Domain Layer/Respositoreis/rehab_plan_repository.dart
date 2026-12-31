import '../Entities/rehab_plan.dart';

abstract class RehabPlanRepository {
  // Assign a new rehabilitation plan
  Future<String> assignRehabPlan(RehabPlan plan);

  // Get all plans assigned to a patient
  Stream<List<RehabPlan>> getPatientRehabPlans(
    String patientId,
    String? physiotherapistId,
  );
  // Get all plans created by a physiotherapist
  Stream<List<RehabPlan>> getPhysiotherapistRehabPlans(
    String physiotherapistId,
  );

  // Get a specific rehabilitation plan
  Future<RehabPlan?> getRehabPlanById(String planId);

  // Update an existing rehabilitation plan
  Future<void> updateRehabPlan(RehabPlan plan);

  // Update rehabilitation plan status
  Future<void> updatePlanStatus({
    required String planId,
    required String status,
  });
}
