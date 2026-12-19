import '../Respositoreis/connection_request_repository.dart';

class GetPatientDetails {
  final ConnectionRequestRepository repository;

  GetPatientDetails({required this.repository});

  Future<Map<String, dynamic>?> call(String patientId) {
    return repository.getPatientDetails(patientId);
  }
}
