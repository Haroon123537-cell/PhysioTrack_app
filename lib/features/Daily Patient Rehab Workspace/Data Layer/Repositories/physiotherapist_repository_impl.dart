import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_user_data_source.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Respositoreis/patient_rehab_repository.dart';

class PhysiotherapistRepositoryImpl implements PhysiotherapistRepository {
  final PhysiotherapistDataSource physiotherapistDataSource;

  PhysiotherapistRepositoryImpl({required this.physiotherapistDataSource});

  @override
  Future<List<AppUser>> getPhysiotherapists() async {
    return await physiotherapistDataSource.getPhysiotherapists();
  }

  @override
  Future<AppUser?> getPhysiotherapistById(String userId) async {
    return await physiotherapistDataSource.getPhysiotherapistById(userId);
  }

  @override
  Future<AppUser?> getPatientById(String patientId) async {
    return await physiotherapistDataSource.getPatientById(patientId);
  }
}
