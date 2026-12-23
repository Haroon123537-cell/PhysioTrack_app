import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_by_id.dart';

class PhysiotherapistProvider extends ChangeNotifier {
  final GetPhysiotherapistById getPhysiotherapistById;

  PhysiotherapistProvider({required this.getPhysiotherapistById});

  AppUser? physiotherapist;

  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchPhysiotherapist(String userId) async {
    isLoading = true;
    errorMessage = null;
    physiotherapist = null;
    notifyListeners();

    try {
      physiotherapist = await getPhysiotherapistById(userId);

      if (physiotherapist == null) {
        errorMessage = 'Physiotherapist information not found.';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
