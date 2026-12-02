import '../Respositoreis/multi_auth_reposi.dart';

class LogoutUser {
  final AuthRepository repository;

  const LogoutUser(this.repository);

  Future<void> call() {
    return repository.logoutUser();
  }
}
