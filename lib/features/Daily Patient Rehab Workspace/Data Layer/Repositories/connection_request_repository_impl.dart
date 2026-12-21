import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/connection_request_repository.dart';

import '../../Domain Layer/Entities/connection_request.dart';
import '../Data Sources/firestore_connection_request_data_source.dart';
import '../Models/connection_request_model.dart';

class ConnectionRequestRepositoryImpl implements ConnectionRequestRepository {
  final FirestoreConnectionRequestDataSource dataSource;

  ConnectionRequestRepositoryImpl({required this.dataSource});

  @override
  Future<String> sendConnectionRequest(ConnectionRequest request) async {
    final requestModel = ConnectionRequestModel(
      id: request.id,
      patientId: request.patientId,
      physiotherapistId: request.physiotherapistId,
      condition: request.condition,
      description: request.description,
      status: request.status,
      createdAt: request.createdAt,
    );

    return await dataSource.createConnectionRequest(requestModel);
  }

  @override
  Stream<List<ConnectionRequest>> getPhysiotherapistRequests(
    String physiotherapistId,
  ) {
    return dataSource.getPhysiotherapistRequests(physiotherapistId).map((
      requests,
    ) {
      return requests.map((request) {
        return ConnectionRequest(
          id: request.id,
          patientId: request.patientId,
          physiotherapistId: request.physiotherapistId,
          condition: request.condition,
          description: request.description,
          status: request.status,
          createdAt: request.createdAt,
        );
      }).toList();
    });
  }

  @override
  Future<Map<String, dynamic>?> getPatientDetails(String patientId) {
    return dataSource.getPatientDetails(patientId);
  }

  @override
  Future<void> updateConnectionRequestStatus({
    required String requestId,
    required String physiotherapistId,
    required String status,
  }) {
    return dataSource.updateConnectionRequestStatus(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
      status: status,
    );
  }

  @override
  Stream<List<ConnectionRequest>> getAcceptedPatients(
    String physiotherapistId,
  ) {
    return dataSource.getAcceptedPatients(physiotherapistId).map((requests) {
      return requests.map((request) {
        return ConnectionRequest(
          id: request.id,
          patientId: request.patientId,
          physiotherapistId: request.physiotherapistId,
          condition: request.condition,
          description: request.description,
          status: request.status,
          createdAt: request.createdAt,
        );
      }).toList();
    });
  }

  @override
  Future<void> removePatient({
    required String requestId,
    required String physiotherapistId,
  }) {
    return dataSource.removePatient(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }

  @override
  Future<void> deleteConnectionRequest({
    required String requestId,
    required String physiotherapistId,
  }) {
    return dataSource.deleteConnectionRequest(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }
}
