import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/notification_repository.dart';

class MarkNotificationAsUnread {
  final NotificationRepository repository;

  MarkNotificationAsUnread(this.repository);

  Future<void> call(String notificationId) {
    return repository.markAsUnread(notificationId);
  }
}
