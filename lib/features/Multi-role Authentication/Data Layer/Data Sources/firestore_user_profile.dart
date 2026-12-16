import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/user_model.dart';

class FirestoreUserDataSource {
  final FirebaseFirestore _firestore;

  FirestoreUserDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Firestore collection name
  static const String _usersCollection = 'users';

  // =========================================
  // CREATE USER PROFILE
  // =========================================

  Future<void> createUserProfile(UserModel user) async {
    await _firestore
        .collection(_usersCollection)
        .doc(user.id)
        .set(user.toMap());
  }

  // =========================================
  // GET USER PROFILE
  // =========================================

  Future<UserModel?> getUserProfile(String userId) async {
    final document = await _firestore
        .collection(_usersCollection)
        .doc(userId)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromMap(document.data()!, id: document.id);
  }

  // =========================================
  // UPDATE USER PROFILE
  // =========================================

  Future<void> updateUserProfile(UserModel user) async {
    await _firestore
        .collection(_usersCollection)
        .doc(user.id)
        .update(user.toMap());
  }

  // =========================================
  // UPDATE EMAIL VERIFICATION STATUS
  // =========================================

  Future<void> updateEmailVerificationStatus(
    String userId,
    bool isVerified,
  ) async {
    await _firestore.collection(_usersCollection).doc(userId).update({
      'isEmailVerified': isVerified,
    });
  }

  Future<void> saveFcmToken({
    required String userId,
    required String token,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fcmToken': token,
      });
    } catch (e) {
      throw Exception('Failed to save FCM token: $e');
    }
  }
}
