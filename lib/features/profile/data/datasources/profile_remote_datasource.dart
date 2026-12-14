import '../../domain/entities/technician_profile.dart';

abstract class ProfileRemoteDataSource {
  Future<TechnicianProfile> getProfileData();
  Future<TechnicianProfile> updateSettings({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  });
}
