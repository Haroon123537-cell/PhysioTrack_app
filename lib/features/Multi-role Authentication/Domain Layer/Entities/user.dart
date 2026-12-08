enum UserRole { patient, physiotherapist }

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final String? profilePicture;

  // Physiotherapist-specific information
  final String? qualification;
  final String? specialization;

  // Account information
  final bool isEmailVerified;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    this.qualification,
    this.specialization,
    this.isEmailVerified = false,
    this.createdAt,
    this.profilePicture,
  });
}
