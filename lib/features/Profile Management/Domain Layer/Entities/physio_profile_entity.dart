import 'profile_entity.dart';

class PhysiotherapistProfileEntity extends ProfileEntity {
  final String qualifications;
  final String specialization;

  const PhysiotherapistProfileEntity({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phoneNumber,
    super.profilePicture,
    super.memberSince,
    required this.qualifications,
    required this.specialization,
  });
}
