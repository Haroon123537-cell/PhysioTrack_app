import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/connection_request_repository.dart';

import '../Entities/connection_request.dart';

class SendConnectionRequest {
  final ConnectionRequestRepository repository;

  SendConnectionRequest({required this.repository});

  Future<String> call(ConnectionRequest request) async {
    return await repository.sendConnectionRequest(request);
  }
}
