import 'dart:async';

import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_accepted_patients.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_details.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_requests.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/update_connection_request_status.dart';

import '../../Domain Layer/Entities/connection_request.dart';

class ConnectionRequestProvider extends ChangeNotifier {
  final GetPhysiotherapistRequests getPhysiotherapistRequests;
  final GetPatientDetails getPatientDetails;

  final UpdateConnectionRequestStatus updateConnectionRequestStatus;
  final GetAcceptedPatients getAcceptedPatients;

  List<ConnectionRequest> acceptedPatients = [];

  bool acceptedPatientsLoading = true;
  String? acceptedPatientsErrorMessage;

  StreamSubscription<List<ConnectionRequest>>? _acceptedPatientsSubscription;

  ConnectionRequestProvider({
    required this.getPhysiotherapistRequests,
    required this.getPatientDetails,
    required this.updateConnectionRequestStatus,
    required this.getAcceptedPatients,
  });

  List<ConnectionRequest> requests = [];
  bool isLoading = true;
  String? errorMessage;

  StreamSubscription<List<ConnectionRequest>>? _subscription;

  void listenToRequests(String physiotherapistId) {
    _subscription?.cancel();

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _subscription = getPhysiotherapistRequests(physiotherapistId).listen(
      (data) {
        requests = data;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        isLoading = false;
        errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<Map<String, dynamic>?> fetchPatientDetails(String patientId) {
    return getPatientDetails(patientId);
  }

  Future<void> updateRequestStatus({
    required String requestId,
    required String physiotherapistId,
    required String status,
  }) async {
    if (status != 'accepted' && status != 'rejected') {
      throw Exception('Invalid request status.');
    }

    await updateConnectionRequestStatus(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
      status: status,
    );
  }

  void listenToAcceptedPatients(String physiotherapistId) {
    _acceptedPatientsSubscription?.cancel();

    acceptedPatientsLoading = true;
    acceptedPatientsErrorMessage = null;
    notifyListeners();

    _acceptedPatientsSubscription = getAcceptedPatients(physiotherapistId)
        .listen(
          (data) {
            acceptedPatients = data;
            acceptedPatientsLoading = false;
            acceptedPatientsErrorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            acceptedPatientsLoading = false;
            acceptedPatientsErrorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _acceptedPatientsSubscription?.cancel();
    super.dispose();
  }
}
