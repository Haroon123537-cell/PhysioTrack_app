import '../Entities/notification_entity.dart';

abstract class NotificationRepository {
  // Save a new notification
  Future<void> createNotification(NotificationEntity notification);

  // Get all notifications for a patient
  Stream<List<NotificationEntity>> getPatientNotifications(String patientId);

  // Mark a notification as read
  Future<void> markAsRead(String notificationId);
  Future<void> markAsUnread(String notificationId);

  // Mark all patient notifications as read
  Future<void> markAllAsRead(String patientId);

  // Delete a notification
  Future<void> deleteNotification(String notificationId);
}
