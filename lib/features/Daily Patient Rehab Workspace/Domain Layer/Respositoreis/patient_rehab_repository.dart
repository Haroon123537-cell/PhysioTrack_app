import 'package:physiotrack_app/features/Multi-role Authentication/Domain Layer/Entities/user.dart';

abstract class PhysiotherapistRepository {
  Future<List<AppUser>> getPhysiotherapists();
}
