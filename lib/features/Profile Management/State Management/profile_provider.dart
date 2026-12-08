import 'package:flutter/foundation.dart';

import '../Domain Layer/Entities/profile_entity.dart';
import '../Domain Layer/Usecase/get_profile_data.dart';
import '../Domain Layer/Usecase/update_profile_data.dart';

class ProfileProvider extends ChangeNotifier {
  final GetProfileData getProfileData;
  final UpdateProfileData updateProfileData;

  ProfileProvider({
    required this.getProfileData,
    required this.updateProfileData,
  });

  // Profile data
  ProfileEntity? profile;

  // Loading states
  bool isLoading = false;
  bool isUpdating = false;

  // Error handling
  String? errorMessage;

  // Get Profile Data
  Future<void> loadProfile(String userId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      profile = await getProfileData(userId);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Update Profile Data
  Future<bool> updateProfile(ProfileEntity updatedProfile) async {
    isUpdating = true;
    errorMessage = null;
    notifyListeners();

    try {
      await updateProfileData(updatedProfile);

      // Update the screen with the new data
      profile = updatedProfile;

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
