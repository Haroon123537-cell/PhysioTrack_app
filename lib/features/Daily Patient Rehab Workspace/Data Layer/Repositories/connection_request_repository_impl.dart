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
      status: request.status,
      createdAt: request.createdAt,
    );

    return await dataSource.createConnectionRequest(requestModel);
  }
}
