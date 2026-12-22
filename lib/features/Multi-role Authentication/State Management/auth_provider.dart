import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Data%20Layer/Data%20Sources/firestore_user_profile.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/check_email.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/get_user_data.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/send_verify_link.dart';

import '../Domain Layer/Usecase/change_pass.dart';
import '../Domain Layer/Usecase/register_user.dart';
import '../Domain Layer/Usecase/login_user.dart';
import '../Domain Layer/Usecase/logout_user.dart';

class AuthProvider extends ChangeNotifier {
  // Use Cases
  final RegisterUser _registerUser;
  final ChangePass _changePass;
  final LoginUser _loginUser;
  final LogoutUser _logoutUser;
  final GetCurrentUser _getCurrentUser;
  final CheckEmail _checkEmailVerification;
  final SendVerifyLink _sendEmailVerification;
  final dynamic _sendPasswordReset;
  bool isPasswordResetPending = false;
  final FirestoreUserDataSource _firestoreUserDataSource;

  StreamSubscription<String>? _tokenSubscription;

  static const String _webVapidKey =
      'BGSb0pnmUD60li9FtjnzAXWQCsv2nq7HLIu__FVSVyZfZPQRgixbPR2feg0dzFrfnYr17Pdga53he0Biilpw35k';

  AuthProvider({
    required this._firestoreUserDataSource,
    required this._registerUser,
    required this._changePass,
    required this._loginUser,
    required this._logoutUser,
    required this._getCurrentUser,
    required this._checkEmailVerification,
    required this._sendEmailVerification,
    required this._sendPasswordReset,
  });

  // States
  bool isLoading = false;
  bool isEmailVerified = false;

  AppUser? currentUser;

  String? errorMessage;
  String? successMessage;

  bool get isAuthenticated => currentUser != null && isEmailVerified;

  // Common Helper Methods

  @override
  void dispose() {
    _tokenSubscription?.cancel();
    super.dispose();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _startAction() {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    final message = error.toString();

    return message.startsWith('Exception: ') ? message.substring(11) : message;
  }

  void clearMessages() {
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  // Handles simple operations with common loading and error handling
  Future<bool> _runSimpleAction(
    Future<void> Function() action,
    String success,
  ) async {
    _startAction();

    try {
      await action();
      successMessage = success;
      return true;
    } catch (error) {
      errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 1. Register User

  Future<bool> registerUser({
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
    _startAction();

    try {
      currentUser = await _registerUser(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        gender: gender,
        dateofbirth: dateofbirth,
        role: role,
        qualification: qualification,
        specialization: specialization,
      );

      isEmailVerified = false;

      await _sendEmailVerification();

      successMessage =
          'Verification email has been sent to your email address.';

      return true;
    } catch (error) {
      errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 2. Login User

  Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    _startAction();

    try {
      currentUser = await _loginUser(email: email, password: password);

      isEmailVerified = await _checkEmailVerification();

      if (!isEmailVerified) {
        errorMessage =
            'Please verify your email before accessing your account.';
        return false;
      }

      currentUser = await _getCurrentUser() ?? currentUser;
      await saveUserFcmToken();

      successMessage = 'Login successful.';
      return true;
    } catch (error) {
      errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 3. Logout User

  Future<bool> logoutUser() {
    return _runSimpleAction(() async {
      await _logoutUser();

      currentUser = null;
      isEmailVerified = false;
    }, 'Logout successful.');
  }

  // 4. Send Email Verification

  Future<bool> sendVerificationEmail() {
    return _runSimpleAction(
      _sendEmailVerification.call,
      'Verification email has been sent to your email address.',
    );
  }

  // 5. Check Email Verification

  Future<bool> checkEmailVerification() async {
    try {
      isEmailVerified = await _checkEmailVerification();

      if (isEmailVerified) {
        currentUser = await _getCurrentUser() ?? currentUser;
        successMessage = 'Your email has been verified.';
      }

      notifyListeners();
      return isEmailVerified;
    } catch (error) {
      errorMessage = _getErrorMessage(error);
      notifyListeners();
      return false;
    }
  }

  // 6. Send Password Reset Email
  Future<bool> sendPasswordReset(String email) async {
    final success = await _runSimpleAction(
      () => _sendPasswordReset(email: email),
      'Password reset email has been sent to your email address.',
    );

    if (success) {
      isPasswordResetPending = true;
      notifyListeners();
    }

    return success;
  }

  //clear password reset dialog
  void clearPasswordResetPending() {
    isPasswordResetPending = false;
    notifyListeners();
  }

  // 7. Change Password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _runSimpleAction(
      () => _changePass(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
      'Password changed successfully.',
    );
  }

  // 8. Initialize Authentication when App Starts

  Future<void> initializeAuth() async {
    _setLoading(true);
    errorMessage = null;

    try {
      currentUser = await _getCurrentUser();

      if (currentUser != null) {
        isEmailVerified = await _checkEmailVerification();

        if (isEmailVerified) {
          currentUser = await _getCurrentUser() ?? currentUser;
          await saveUserFcmToken();
        }
      } else {
        isEmailVerified = false;
      }
    } catch (error) {
      errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveUserFcmToken() async {
    if (currentUser == null) return;

    await FirebaseMessaging.instance.requestPermission();

    // ignore: deprecated_member_use
    final token = await FirebaseMessaging.instance.getToken(
      vapidKey: kIsWeb ? _webVapidKey : null,
    );

    if (token != null) {
      await _firestoreUserDataSource.saveFcmToken(
        userId: currentUser!.id,
        token: token,
      );
    }

    // Listen for token changes

    // ignore: deprecated_member_use
    _tokenSubscription ??= FirebaseMessaging.instance.onTokenRefresh.listen((
      newToken,
    ) async {
      final user = currentUser;

      if (user != null) {
        try {
          await _firestoreUserDataSource.saveFcmToken(
            userId: user.id,
            token: newToken,
          );
        } catch (e) {
          debugPrint('Failed to update FCM token: $e');
        }
      }
    });
  }
}
