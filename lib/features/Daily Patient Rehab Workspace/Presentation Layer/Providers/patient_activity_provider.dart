import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../Domain Layer/Entities/patient_activity_entity.dart';
import '../../Domain Layer/Usecase/submit_patient_activities.dart';
import '../../Domain Layer/Usecase/get_patient_activities.dart';
import '../../Domain Layer/Usecase/get_physiotherapist_patient_activities.dart';

class PatientActivityProvider extends ChangeNotifier {
  final SubmitPatientActivities _submitPatientActivities;
  final GetPatientActivities _getPatientActivities;
  final GetPhysiotherapistPatientActivities
  _getPhysiotherapistPatientActivities;

  PatientActivityProvider({
    required SubmitPatientActivities submitPatientActivities,
    required GetPatientActivities getPatientActivities,
    required GetPhysiotherapistPatientActivities
    getPhysiotherapistPatientActivities,
  }) : _submitPatientActivities = submitPatientActivities,
       _getPatientActivities = getPatientActivities,
       _getPhysiotherapistPatientActivities =
           getPhysiotherapistPatientActivities;

  List<PatientActivityEntity> patientActivities = [];

  bool isLoading = false;
  bool isSubmitting = false;
  String? errorMessage;

  StreamSubscription<List<PatientActivityEntity>>? _subscription;

  // Submit today's completed exercise activities.
  Future<bool> submitActivities(List<PatientActivityEntity> activities) async {
    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _submitPatientActivities(activities);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  // Listen to a patient's activity history.
  void listenToPatientActivities(String patientId) {
    _subscription?.cancel();

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _subscription = _getPatientActivities(patientId).listen(
      (activities) {
        patientActivities = activities;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        errorMessage = error.toString();
        isLoading = false;
        notifyListeners();
      },
    );
  }

  // Listen to activities belonging to a physiotherapist's patients.
  void listenToPhysiotherapistPatientActivities(String physiotherapistId) {
    _subscription?.cancel();

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _subscription = _getPhysiotherapistPatientActivities(physiotherapistId)
        .listen(
          (activities) {
            patientActivities = activities;
            isLoading = false;
            errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            errorMessage = error.toString();
            isLoading = false;
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
