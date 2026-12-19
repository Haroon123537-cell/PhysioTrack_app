import '../Entities/connection_request.dart';
import '../Respositoreis/connection_request_repository.dart';

class GetAcceptedPatients {
  final ConnectionRequestRepository repository;

  GetAcceptedPatients({required this.repository});

  Stream<List<ConnectionRequest>> call(String physiotherapistId) {
    return repository.getAcceptedPatients(physiotherapistId);
  }
}
