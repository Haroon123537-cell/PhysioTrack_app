import '../../Domain Layer/Entities/profile_entity.dart';
import '../../Domain Layer/Entities/patient_profile_entity.dart';
import '../../Domain Layer/Entities/physio_profile_entity.dart';
import '../../Domain Layer/Respositoreis/profile_repository.dart';

import '../../../Multi-role Authentication/Data Layer/Data Sources/firestore_user_profile.dart';
import '../../../Multi-role Authentication/Data Layer/Models/user_model.dart';
import '../../../Multi-role Authentication/Domain Layer/Entities/user.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirestoreUserDataSource firestoreDataSource;

  ProfileRepositoryImpl({required this.firestoreDataSource});

  // GET PROFILE DATA
  @override
  Future<ProfileEntity> getData(String userId) async {
    final user = await firestoreDataSource.getUserProfile(userId);

    if (user == null) {
      throw Exception('User profile not found.');
    }

    if (user.role == UserRole.patient) {
      return PatientProfileEntity(
        userId: user.id,
        fullName: user.fullName,
        email: user.email,
        phoneNumber: user.phoneNumber,
        profilePicture: user.profilePicture,
        memberSince: user.createdAt,
      );
    }

    return PhysiotherapistProfileEntity(
      userId: user.id,
      fullName: user.fullName,
      email: user.email,
      phoneNumber: user.phoneNumber,
      profilePicture: user.profilePicture,
      memberSince: user.createdAt,
      qualifications: user.qualification ?? '',
      specialization: user.specialization ?? '',
    );
  }

  // UPDATE PROFILE DATA
  @override
  Future<void> updateData(ProfileEntity profile) async {
    final existingUser = await firestoreDataSource.getUserProfile(
      profile.userId,
    );

    if (existingUser == null) {
      throw Exception('User profile not found.');
    }

    final isPatient = profile is PatientProfileEntity;

    final updatedUser = UserModel(
      id: profile.userId,
      fullName: profile.fullName,
      email: profile.email,
      phoneNumber: profile.phoneNumber,

      // Preserve existing gender and date of birth
      gender: existingUser.gender,
      dateofbirth: existingUser.dateofbirth,

      role: isPatient ? UserRole.patient : UserRole.physiotherapist,
      qualification: profile is PhysiotherapistProfileEntity
          ? profile.qualifications
          : null,
      specialization: profile is PhysiotherapistProfileEntity
          ? profile.specialization
          : null,
      profilePicture: profile.profilePicture,
      isEmailVerified: existingUser.isEmailVerified,
      createdAt: existingUser.createdAt,
    );

    await firestoreDataSource.updateUserProfile(updatedUser);
  }
}
