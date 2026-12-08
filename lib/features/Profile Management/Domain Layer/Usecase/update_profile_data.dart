import '../Respositoreis/profile_repository.dart';
import '../Entities/profile_entity.dart';

class UpdateProfileData {
  final ProfileRepository repository;

  const UpdateProfileData(this.repository);

  Future<void> call(ProfileEntity profile) {
    return repository.updateData(profile);
  }
}
