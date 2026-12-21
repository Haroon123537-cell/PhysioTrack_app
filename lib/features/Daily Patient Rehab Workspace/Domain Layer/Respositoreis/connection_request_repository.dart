import '../Entities/connection_request.dart';

abstract class ConnectionRequestRepository {
  Future<String> sendConnectionRequest(ConnectionRequest request);

  Stream<List<ConnectionRequest>> getPhysiotherapistRequests(
    String physiotherapistId,
  );

  Future<Map<String, dynamic>?> getPatientDetails(String patientId);
  // Accept or reject a connection request
  Future<void> updateConnectionRequestStatus({
    required String requestId,
    required String physiotherapistId,
    required String status,
  });

  // Get accepted patients for a physiotherapist
  Stream<List<ConnectionRequest>> getAcceptedPatients(String physiotherapistId);
  Future<void> removePatient({
    required String requestId,
    required String physiotherapistId,
  });

  Future<void> deleteConnectionRequest({
    required String requestId,
    required String physiotherapistId,
  });
}
