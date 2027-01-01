import 'package:flutter/foundation.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

class PhysioDashboardProvider extends ChangeNotifier {
  final RehabPlanProvider _rehabPlanProvider;
  final PatientActivityProvider _patientActivityProvider;

  double _overallExerciseCompletion = 0;

  double get overallExerciseCompletion => _overallExerciseCompletion;

  PhysioDashboardProvider({
    required RehabPlanProvider rehabPlanProvider,
    required PatientActivityProvider patientActivityProvider,
  }) : _rehabPlanProvider = rehabPlanProvider,
       _patientActivityProvider = patientActivityProvider {
    _rehabPlanProvider.addListener(_calculateCompletion);
    _patientActivityProvider.addListener(_calculateCompletion);

    _calculateCompletion();
  }

  void _calculateCompletion() {
    final activePlans = _rehabPlanProvider.physiotherapistPlans
        .where((plan) => plan.status.toLowerCase() == 'active')
        .toList();

    int totalScheduledSessions = 0;
    int totalCompletedSessions = 0;

    final activePlanIds = activePlans.map((plan) => plan.id).toSet();

    for (final plan in activePlans) {
      final weeks =
          int.tryParse(
            RegExp(r'\d+').firstMatch(plan.duration)?.group(0) ?? '',
          ) ??
          1;

      for (final exercise in plan.exercises) {
        totalScheduledSessions += exercise.scheduledDays.length * weeks;
      }
    }

    totalCompletedSessions = _patientActivityProvider.patientActivities
        .where(
          (activity) =>
              activity.isCompleted &&
              activePlanIds.contains(activity.rehabPlanId),
        )
        .length;

    final newPercentage = totalScheduledSessions == 0
        ? 0.0
        : (totalCompletedSessions / totalScheduledSessions * 100).clamp(
            0.0,
            100.0,
          );

    if (_overallExerciseCompletion != newPercentage) {
      _overallExerciseCompletion = newPercentage;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _rehabPlanProvider.removeListener(_calculateCompletion);
    _patientActivityProvider.removeListener(_calculateCompletion);
    super.dispose();
  }
}
