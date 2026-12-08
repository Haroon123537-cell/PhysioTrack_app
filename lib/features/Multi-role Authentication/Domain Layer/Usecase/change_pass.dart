import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Respositoreis/multi_auth_reposi.dart';

class ChangePass {
  final AuthRepository repository;

  const ChangePass({required this.repository});

  Future<void> call({required String newPassword}) {
    return repository.changePassword(newPassword: newPassword);
  }
}
