abstract class ProfileEntity {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profilePicture;
  final DateTime? memberSince;

  const ProfileEntity({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profilePicture,
    this.memberSince,
  });
}
