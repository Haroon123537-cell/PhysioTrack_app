import 'dart:async';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/notification_entity.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/create_notification.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/delete_connection_request.dart';

import '../../Domain Layer/Usecase/remove_patient.dart';

import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_accepted_patients.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_details.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_requests.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/update_connection_request_status.dart';

import '../../Domain Layer/Entities/connection_request.dart';

class ConnectionRequestProvider extends ChangeNotifier {
  final GetPhysiotherapistRequests getPhysiotherapistRequests;
  final GetPatientDetails getPatientDetails;
  final DeleteConnectionRequest deleteConnectionRequest;
  final UpdateConnectionRequestStatus updateConnectionRequestStatus;
  final GetAcceptedPatients getAcceptedPatients;
  final RemovePatient removePatient;

  List<ConnectionRequest> acceptedPatients = [];

  bool acceptedPatientsLoading = true;
  String? acceptedPatientsErrorMessage;
  final CreateNotification createNotification;

  StreamSubscription<List<ConnectionRequest>>? _acceptedPatientsSubscription;

  ConnectionRequestProvider({
    required this.getPhysiotherapistRequests,
    required this.getPatientDetails,
    required this.deleteConnectionRequest,
    required this.updateConnectionRequestStatus,
    required this.getAcceptedPatients,
    required this.removePatient,
    required this.createNotification,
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

    final request = requests.firstWhere((request) => request.id == requestId);

    // First update the connection request.
    await updateConnectionRequestStatus(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
      status: status,
    );

    // Then notify the patient.
    await createNotification(
      NotificationEntity(
        id: '',
        userId: request.patientId,
        title: status == 'accepted'
            ? 'Connection Request Accepted'
            : 'Connection Request Declined',
        message: status == 'accepted'
            ? 'Your physiotherapist has accepted your connection request.'
            : 'Your physiotherapist has declined your connection request.',
        type: status == 'accepted'
            ? NotificationType.requestAccepted
            : NotificationType.requestDeclined,
        createdAt: DateTime.now(),
        relatedId: request.id,
      ),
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

  Future<void> removeAcceptedPatient({
    required String requestId,
    required String physiotherapistId,
  }) async {
    await removePatient(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }

  Future<void> deletePendingRequest({
    required String requestId,
    required String physiotherapistId,
  }) async {
    await deleteConnectionRequest(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _acceptedPatientsSubscription?.cancel();
    super.dispose();
  }
}
