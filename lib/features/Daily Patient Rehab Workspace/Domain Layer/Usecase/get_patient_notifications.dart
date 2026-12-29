import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Respositoreis/notification_repository.dart';

import '../Entities/notification_entity.dart';

class GetPatientNotifications {
  final NotificationRepository repository;

  GetPatientNotifications(this.repository);

  Stream<List<NotificationEntity>> call(String patientId) {
    return repository.getPatientNotifications(patientId);
  }
}
