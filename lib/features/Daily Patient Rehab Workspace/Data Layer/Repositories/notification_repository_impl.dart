import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/notification_repository.dart';

import '../../Domain Layer/Entities/notification_entity.dart';
import '../Data Sources/firestore_notification_data_source.dart';
import '../Models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final FirestoreNotificationDataSource dataSource;

  NotificationRepositoryImpl({required this.dataSource});

  @override
  Future<void> createNotification(NotificationEntity notification) {
    final model = NotificationModel(
      id: notification.id,
      userId: notification.userId,
      title: notification.title,
      message: notification.message,
      type: notification.type,
      createdAt: notification.createdAt,
      isRead: notification.isRead,
      relatedId: notification.relatedId,
    );

    return dataSource.createNotification(model);
  }

  @override
  Stream<List<NotificationEntity>> getPatientNotifications(String patientId) {
    return dataSource.getPatientNotifications(patientId);
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return dataSource.markAsRead(notificationId);
  }

  @override
  Future<void> markAllAsRead(String patientId) {
    return dataSource.markAllAsRead(patientId);
  }

  @override
  Future<void> deleteNotification(String notificationId) {
    return dataSource.deleteNotification(notificationId);
  }

  @override
  Future<void> markAsUnread(String notificationId) =>
      dataSource.markAsUnread(notificationId);
}
