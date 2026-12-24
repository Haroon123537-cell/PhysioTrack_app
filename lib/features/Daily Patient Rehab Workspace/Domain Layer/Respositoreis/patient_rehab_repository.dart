import 'package:physiotrack_app/features/Multi-role Authentication/Domain Layer/Entities/user.dart';

abstract class PhysiotherapistRepository {
  Future<List<AppUser>> getPhysiotherapists();

  // Fetch one physiotherapist using their UID.
  Future<AppUser?> getPhysiotherapistById(String userId);
  Future<AppUser?> getPatientById(String patientId);
}
