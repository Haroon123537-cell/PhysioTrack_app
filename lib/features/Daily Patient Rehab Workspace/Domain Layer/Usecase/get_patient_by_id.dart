import 'package:physiotrack_app/features/Multi-role Authentication/Domain Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Respositoreis/patient_rehab_repository.dart';

class GetPatientById {
  final PhysiotherapistRepository repository;

  GetPatientById({required this.repository});

  Future<AppUser?> call(String patientId) async {
    return await repository.getPatientById(patientId);
  }
}
