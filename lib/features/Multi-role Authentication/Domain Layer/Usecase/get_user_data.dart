import '../Entities/user.dart';
import '../Respositoreis/multi_auth_reposi.dart';

class GetCurrentUser {
  final AuthRepository repository;

  const GetCurrentUser(this.repository);

  Future<AppUser?> call() {
    return repository.getCurrentUser();
  }
}
