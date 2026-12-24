import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Multi-role Authentication/Domain Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Usecase/get_patient_by_id.dart';

class PatientProvider extends ChangeNotifier {
  final GetPatientById getPatientById;

  PatientProvider({required this.getPatientById});

  AppUser? patient;
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchPatient(String patientId) async {
    isLoading = true;
    errorMessage = null;
    patient = null;
    notifyListeners();

    try {
      patient = await getPatientById(patientId);

      if (patient == null) {
        errorMessage = 'Patient not found.';
      }
    } catch (e) {
      errorMessage = 'Failed to load patient details.';
      debugPrint('Fetch patient error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
