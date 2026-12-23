import 'package:physiotrack_app/features/Multi-role Authentication/Domain Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Respositoreis/patient_rehab_repository.dart';

class GetPhysiotherapistById {
  final PhysiotherapistRepository repository;

  GetPhysiotherapistById({required this.repository});

  Future<AppUser?> call(String userId) async {
    return await repository.getPhysiotherapistById(userId);
  }
}
