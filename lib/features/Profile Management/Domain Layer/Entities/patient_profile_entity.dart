import 'profile_entity.dart';

class PatientProfileEntity extends ProfileEntity {
  const PatientProfileEntity({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phoneNumber,
    super.profilePicture,
    super.memberSince,
  });
}
