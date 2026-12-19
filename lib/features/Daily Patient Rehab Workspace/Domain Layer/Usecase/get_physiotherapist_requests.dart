import '../Entities/connection_request.dart';
import '../Respositoreis/connection_request_repository.dart';

class GetPhysiotherapistRequests {
  final ConnectionRequestRepository repository;

  GetPhysiotherapistRequests({required this.repository});

  Stream<List<ConnectionRequest>> call(String physiotherapistId) {
    return repository.getPhysiotherapistRequests(physiotherapistId);
  }
}
