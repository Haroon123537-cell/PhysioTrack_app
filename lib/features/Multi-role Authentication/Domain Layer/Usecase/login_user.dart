import '../Entities/user.dart';
import '../Respositoreis/multi_auth_reposi.dart';

class LoginUser {
  final AuthRepository repository;

  const LoginUser(this.repository);

  Future<AppUser> call({required String email, required String password}) {
    return repository.loginUser(email: email, password: password);
  }
}
