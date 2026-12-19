import '../../Domain Layer/Entities/user.dart';
import '../../Domain Layer/Respositoreis/multi_auth_reposi.dart';

import '../Data Sources/firebase_auth_datasource.dart';
import '../Data Sources/firestore_user_profile.dart';
import '../Models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource authDataSource;
  final FirestoreUserDataSource firestoreDataSource;

  AuthRepositoryImpl({
    required this.authDataSource,
    required this.firestoreDataSource,
  });

  // =========================================
  // REGISTER USER
  // =========================================

  @override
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
  }) async {
    final uid = await authDataSource.registerUser(
      email: email,
      password: password,
    );

    final user = UserModel(
      id: uid,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      gender: gender,
      dateofbirth: dateofbirth,
      role: role,
      qualification: role == UserRole.physiotherapist ? qualification : null,
      specialization: role == UserRole.physiotherapist ? specialization : null,
      isEmailVerified: false,
    );

    await firestoreDataSource.createUserProfile(user);

    return user as AppUser;
  }

  // =========================================
  // LOGIN USER
  // =========================================

  @override
  Future<AppUser> loginUser({
    required String email,
    required String password,
  }) async {
    final uid = await authDataSource.loginUser(
      email: email,
      password: password,
    );

    final user = await firestoreDataSource.getUserProfile(uid);

    if (user == null) {
      throw Exception('User profile not found.');
    }

    return user as AppUser;
  }

  // =========================================
  // LOGOUT USER
  // =========================================

  @override
  Future<void> logoutUser() {
    return authDataSource.logoutUser();
  }

  // =========================================
  // GET CURRENT USER
  // =========================================

  @override
  Future<AppUser?> getCurrentUser() async {
    final uid = authDataSource.currentUserId;

    if (uid == null) {
      return null;
    }

    final user = await firestoreDataSource.getUserProfile(uid);
    return user as AppUser?;
  }

  // =========================================
  // SEND EMAIL VERIFICATION
  // =========================================

  @override
  Future<void> sendEmailVerification() {
    return authDataSource.sendEmailVerification();
  }

  // =========================================
  // CHECK EMAIL VERIFICATION
  // =========================================

  @override
  Future<bool> checkEmailVerification() async {
    final isVerified = await authDataSource.checkEmailVerification();

    final uid = authDataSource.currentUserId;

    if (uid != null) {
      await firestoreDataSource.updateEmailVerificationStatus(uid, isVerified);
    }

    return isVerified;
  }

  // =========================================
  // SEND PASSWORD RESET
  // =========================================

  @override
  Future<void> sendPasswordReset({required String email}) {
    return authDataSource.sendPasswordReset(email: email);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return authDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
