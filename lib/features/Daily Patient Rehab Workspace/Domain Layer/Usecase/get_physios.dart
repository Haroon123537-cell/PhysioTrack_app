import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';

import '../Respositoreis/patient_rehab_repository.dart';

class GetPhysiotherapists {
  final PhysiotherapistRepository repository;

  GetPhysiotherapists(this.repository);

  Future<List<AppUser>> call() async {
    return await repository.getPhysiotherapists();
  }
}
