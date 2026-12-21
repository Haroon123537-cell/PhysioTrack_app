import '../Respositoreis/connection_request_repository.dart';

class DeleteConnectionRequest {
  final ConnectionRequestRepository repository;

  DeleteConnectionRequest(this.repository);

  Future<void> call({
    required String requestId,
    required String physiotherapistId,
  }) {
    return repository.deleteConnectionRequest(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }
}
