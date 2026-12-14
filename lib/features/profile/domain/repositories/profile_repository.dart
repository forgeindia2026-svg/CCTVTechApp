import '../entities/technician_profile.dart';

abstract class ProfileRepository {
  Future<TechnicianProfile> getProfileData();
  Future<TechnicianProfile> updateSettings({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  });
}
