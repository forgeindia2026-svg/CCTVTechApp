import '../entities/technician_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfileDataUseCase {
  final ProfileRepository repository;

  GetProfileDataUseCase({required this.repository});

  Future<TechnicianProfile> execute() {
    return repository.getProfileData();
  }
}

class UpdateProfileSettingsUseCase {
  final ProfileRepository repository;

  UpdateProfileSettingsUseCase({required this.repository});

  Future<TechnicianProfile> execute({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  }) {
    return repository.updateSettings(
      notificationsEnabled: notificationsEnabled,
      languageCode: languageCode,
      themeMode: themeMode,
      isOnline: isOnline,
    );
  }
}
