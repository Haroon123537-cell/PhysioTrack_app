import '../Entities/user.dart';

abstract class AuthRepository {
  // Register Patient or Physiotherapist
  Future<AppUser> registerUser({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String gender,
    required DateTime dateofbirth,
    required UserRole role,
    String? qualification,
    String? specialization,
  });

  // Login using email and password
  Future<AppUser> loginUser({required String email, required String password});

  // Logout current user
  Future<void> logoutUser();

  // Get currently logged-in user's profile
  Future<AppUser?> getCurrentUser();

  // Send email verification link
  Future<void> sendEmailVerification();

  // Check whether the email has been verified
  Future<bool> checkEmailVerification();

  // Send password reset email
  Future<void> sendPasswordReset({required String email});

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
