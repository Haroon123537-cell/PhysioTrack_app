import '../Entities/profile_entity.dart';

abstract class ProfileRepository {
  // Fetch patient or physiotherapist profile
  Future<ProfileEntity> getData(String userId);

  // Update patient or physiotherapist profile
  Future<void> updateData(ProfileEntity profile);
}
