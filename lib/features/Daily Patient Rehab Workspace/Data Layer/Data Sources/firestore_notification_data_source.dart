import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/notification_model.dart';

class FirestoreNotificationDataSource {
  final FirebaseFirestore _firestore;

  FirestoreNotificationDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  // 1. Create notification
  Future<void> createNotification(NotificationModel notification) async {
    await _notifications.add(notification.toMap());
  }

  // 2. Get patient notifications in real time
  Stream<List<NotificationModel>> getPatientNotifications(String patientId) {
    return _notifications
        .where('userId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // 3. Mark one notification as read
  Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  // 4. Mark all patient notifications as read
  Future<void> markAllAsRead(String patientId) async {
    final snapshot = await _notifications
        .where('userId', isEqualTo: patientId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  // 5. Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _notifications.doc(notificationId).delete();
  }

  Future<void> markAsUnread(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': false});
  }
}
