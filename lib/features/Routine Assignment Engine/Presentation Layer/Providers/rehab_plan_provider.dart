import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../Domain Layer/Entities/rehab_plan.dart';
import '../../Domain Layer/Usecase/assign_rehab_plan.dart';
import '../../Domain Layer/Usecase/get_patient_rehab_plans.dart';
import '../../Domain Layer/Usecase/get_physiotherapist_rehab_plans.dart';
import '../../Domain Layer/Usecase/get_rehab_plan_by_id.dart';
import '../../Domain Layer/Usecase/update_rehab_plan.dart';
import '../../Domain Layer/Usecase/update_plan_status.dart';

class RehabPlanProvider extends ChangeNotifier {
  final AssignRehabPlan assignRehabPlan;
  final GetPatientRehabPlans getPatientRehabPlans;
  final GetPhysiotherapistRehabPlans getPhysiotherapistRehabPlans;
  final GetRehabPlanById getRehabPlanById;
  final UpdateRehabPlan updateRehabPlan;
  final UpdatePlanStatus updatePlanStatus;

  RehabPlanProvider({
    required this.assignRehabPlan,
    required this.getPatientRehabPlans,
    required this.getPhysiotherapistRehabPlans,
    required this.getRehabPlanById,
    required this.updateRehabPlan,
    required this.updatePlanStatus,
  });

  // Patient plans
  List<RehabPlan> patientPlans = [];
  bool patientPlansLoading = false;
  String? patientPlansErrorMessage;

  // Physiotherapist plans
  List<RehabPlan> physiotherapistPlans = [];
  bool physiotherapistPlansLoading = false;
  String? physiotherapistPlansErrorMessage;

  // Plan operations
  bool isProcessing = false;
  String? operationErrorMessage;

  StreamSubscription<List<RehabPlan>>? _patientPlansSubscription;
  StreamSubscription<List<RehabPlan>>? _physiotherapistPlansSubscription;

  // Listen to plans assigned to a patient.
  void listenToPatientPlans({
    required String patientId,
    String? physiotherapistId,
  }) {
    debugPrint('QUERY PATIENT ID: $patientId');
    debugPrint('QUERY PHYSIOTHERAPIST ID: $physiotherapistId');
    _patientPlansSubscription?.cancel();

    patientPlansLoading = true;
    patientPlansErrorMessage = null;
    patientPlans = [];
    notifyListeners();

    _patientPlansSubscription =
        getPatientRehabPlans(
          patientId: patientId,
          physiotherapistId: physiotherapistId,
        ).listen(
          (plans) {
            patientPlans = plans;
            patientPlansLoading = false;
            patientPlansErrorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            patientPlansLoading = false;
            patientPlansErrorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  // Listen to plans assigned by a physiotherapist.
  void listenToPhysiotherapistPlans(String physiotherapistId) {
    _physiotherapistPlansSubscription?.cancel();

    physiotherapistPlansLoading = true;
    physiotherapistPlansErrorMessage = null;
    physiotherapistPlans = [];
    notifyListeners();

    _physiotherapistPlansSubscription =
        getPhysiotherapistRehabPlans(physiotherapistId).listen(
          (plans) {
            physiotherapistPlans = plans;
            physiotherapistPlansLoading = false;
            physiotherapistPlansErrorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            physiotherapistPlansLoading = false;
            physiotherapistPlansErrorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  // Assign a new rehabilitation plan.
  Future<String?> assignPlan(RehabPlan plan) async {
    isProcessing = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final planId = await assignRehabPlan(plan);
      return planId;
    } catch (error) {
      operationErrorMessage = error.toString();
      return null;
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  // Fetch one rehabilitation plan by ID.
  Future<RehabPlan?> fetchPlanById(String planId) async {
    try {
      operationErrorMessage = null;
      return await getRehabPlanById(planId);
    } catch (error) {
      operationErrorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  // Update an existing rehabilitation plan.
  Future<bool> updatePlan(RehabPlan plan) async {
    isProcessing = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await updateRehabPlan(plan);
      return true;
    } catch (error) {
      operationErrorMessage = error.toString();
      return false;
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  // Update rehabilitation plan status.
  Future<bool> changePlanStatus({
    required String planId,
    required String status,
  }) async {
    isProcessing = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await updatePlanStatus(planId: planId, status: status);
      return true;
    } catch (error) {
      operationErrorMessage = error.toString();
      return false;
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _patientPlansSubscription?.cancel();
    _physiotherapistPlansSubscription?.cancel();
    super.dispose();
  }
}
