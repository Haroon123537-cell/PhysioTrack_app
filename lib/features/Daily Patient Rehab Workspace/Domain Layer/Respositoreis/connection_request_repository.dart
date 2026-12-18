import '../Entities/connection_request.dart';

abstract class ConnectionRequestRepository {
  Future<String> sendConnectionRequest(ConnectionRequest request);
}
