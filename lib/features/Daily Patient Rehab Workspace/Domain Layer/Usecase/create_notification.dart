import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/notification_repository.dart';

import '../Entities/notification_entity.dart';

class CreateNotification {
  final NotificationRepository repository;

  CreateNotification(this.repository);

  Future<void> call(NotificationEntity notification) {
    return repository.createNotification(notification);
  }
}
