import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/mark_notification_as_unread.dart';

import '../../Domain Layer/Entities/notification_entity.dart';
import '../../Domain Layer/Usecase/create_notification.dart';
import '../../Domain Layer/Usecase/get_patient_notifications.dart';
import '../../Domain Layer/Usecase/mark_notification_as_read.dart';
import '../../Domain Layer/Usecase/mark_all_notifications_as_read.dart';
import '../../Domain Layer/Usecase/delete_notification.dart';

class NotificationProvider extends ChangeNotifier {
  final CreateNotification _createNotification;
  final GetPatientNotifications _getPatientNotifications;
  final MarkNotificationAsRead _markNotificationAsRead;
  final MarkAllNotificationsAsRead _markAllNotificationsAsRead;
  final DeleteNotification _deleteNotification;
  final MarkNotificationAsUnread _markNotificationAsUnread;

  NotificationProvider({
    required CreateNotification createNotification,
    required GetPatientNotifications getPatientNotifications,
    required MarkNotificationAsRead markNotificationAsRead,
    required MarkAllNotificationsAsRead markAllNotificationsAsRead,
    required DeleteNotification deleteNotification,
    required MarkNotificationAsUnread markNotificationAsUnread,
  }) : _createNotification = createNotification,
       _getPatientNotifications = getPatientNotifications,
       _markNotificationAsRead = markNotificationAsRead,
       _markAllNotificationsAsRead = markAllNotificationsAsRead,
       _markNotificationAsUnread = markNotificationAsUnread,
       _deleteNotification = deleteNotification;

  List<NotificationEntity> notifications = [];

  bool isLoading = false;
  String? errorMessage;

  StreamSubscription<List<NotificationEntity>>? _subscription;

  // Unread notification count
  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  // Listen to patient notifications
  void listenToNotifications(String patientId) {
    _subscription?.cancel();

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _subscription = _getPatientNotifications(patientId).listen(
      (data) {
        notifications = data;
        isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        errorMessage = error.toString();
        isLoading = false;
        notifyListeners();
      },
    );
  }

  // Create notification
  Future<bool> createNotification(NotificationEntity notification) async {
    try {
      await _createNotification(notification);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _markNotificationAsRead(notificationId);
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead(String patientId) async {
    try {
      await _markAllNotificationsAsRead(patientId);
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _deleteNotification(notificationId);
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> markAsUnread(String notificationId) async {
    try {
      await _markNotificationAsUnread(notificationId);
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
