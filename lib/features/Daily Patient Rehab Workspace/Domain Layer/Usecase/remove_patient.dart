import '../Respositoreis/connection_request_repository.dart';

class RemovePatient {
  final ConnectionRequestRepository repository;

  RemovePatient(this.repository);

  Future<void> call({
    required String requestId,
    required String physiotherapistId,
  }) {
    return repository.removePatient(
      requestId: requestId,
      physiotherapistId: physiotherapistId,
    );
  }
}
