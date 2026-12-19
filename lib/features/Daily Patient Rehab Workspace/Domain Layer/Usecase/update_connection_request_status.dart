import '../Respositoreis/connection_request_repository.dart';

class UpdateConnectionRequestStatus {
  final ConnectionRequestRepository repository;

  UpdateConnectionRequestStatus({required this.repository});

  Future<void> call({
    required String requestId,
    required String physiotherapistId,
    required String status,
  }) {
    return repository.updateConnectionRequestStatus(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
      status: status,
    );
  }
}
