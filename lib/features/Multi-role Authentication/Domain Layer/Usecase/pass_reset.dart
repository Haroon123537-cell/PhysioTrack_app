//import '../entities/user.dart';
import '../Respositoreis/multi_auth_reposi.dart';

class PassReset {
  final AuthRepository repository;

  const PassReset(this.repository);

  Future<void> call({required String email}) {
    return repository.sendPasswordReset(email: email);
  }
}
