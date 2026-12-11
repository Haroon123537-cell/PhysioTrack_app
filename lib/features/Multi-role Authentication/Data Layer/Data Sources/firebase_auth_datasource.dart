import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthDataSource {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthDataSource({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  // Get currently authenticated user's UID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  // =========================================
  // REGISTER USER
  // =========================================

  Future<String> registerUser({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to create user account.');
    }

    return user.uid;
  }

  // =========================================
  // LOGIN USER
  // =========================================

  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to login user.');
    }

    return user.uid;
  }

  // =========================================
  // LOGOUT USER
  // =========================================

  Future<void> logoutUser() async {
    await _firebaseAuth.signOut();
  }

  // =========================================
  // CHANGE PASSWORD
  // =========================================
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;

    if (user == null || user.email == null) {
      throw Exception('No authenticated user found.');
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);

    await user.updatePassword(newPassword);
  }

  // =========================================
  // SEND EMAIL VERIFICATION
  // =========================================

  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    await user.sendEmailVerification();
  }

  // =========================================
  // CHECK EMAIL VERIFICATION
  // =========================================

  Future<bool> checkEmailVerification() async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      return false;
    }

    // Refresh the user's information from Firebase
    await user.reload();

    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  // =========================================
  // SEND PASSWORD RESET EMAIL
  // =========================================

  Future<void> sendPasswordReset({required String email}) async {
    final actionCodeSettings = ActionCodeSettings(
      url: 'https://physiotrack-3c293.web.app/#/password-reset-success',
      handleCodeInApp: false,
      androidPackageName: 'com.example.physiotrack_app',
    );

    await _firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
      actionCodeSettings: actionCodeSettings,
    );
  }
}
