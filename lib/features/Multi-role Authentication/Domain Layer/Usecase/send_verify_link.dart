import '../Respositoreis/multi_auth_reposi.dart';

class SendVerifyLink {
  final AuthRepository repository;

  const SendVerifyLink(this.repository);

  Future<void> call() {
    return repository.sendEmailVerification();
  }
}
