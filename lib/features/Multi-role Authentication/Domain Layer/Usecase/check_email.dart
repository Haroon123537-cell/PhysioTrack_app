import '../Respositoreis/multi_auth_reposi.dart';

class CheckEmail {
  final AuthRepository repository;

  const CheckEmail(this.repository);

  Future<bool> call() {
    return repository.checkEmailVerification();
  }
}
