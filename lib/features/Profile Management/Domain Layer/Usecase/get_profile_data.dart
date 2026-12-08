import '../Respositoreis/profile_repository.dart';
import '../Entities/profile_entity.dart';

class GetProfileData {
  final ProfileRepository repository;

  const GetProfileData(this.repository);

  Future<ProfileEntity> call(String userId) {
    return repository.getData(userId);
  }
}
