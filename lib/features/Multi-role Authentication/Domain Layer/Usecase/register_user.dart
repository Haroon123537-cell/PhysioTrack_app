import '../Entities/user.dart';
import '../Respositoreis/multi_auth_reposi.dart';

class RegisterUser {
  final AuthRepository repository;

  const RegisterUser(this.repository);

  Future<AppUser> call({
    required String fullName,
    required String email,
    required String gender,
    required DateTime dateofbirth,
    required String phoneNumber,
    required String password,
    required UserRole role,
    String? qualification,
    String? specialization,
  }) {
    return repository.registerUser(
      fullName: fullName,
      email: email,
      gender: gender,
      dateofbirth: dateofbirth,
      phoneNumber: phoneNumber,
      password: password,
      role: role,
      qualification: qualification,
      specialization: specialization,
    );
  }
}
