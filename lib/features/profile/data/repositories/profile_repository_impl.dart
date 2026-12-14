import '../../domain/entities/technician_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<TechnicianProfile> getProfileData() async {
    return await remoteDataSource.getProfileData();
  }

  @override
  Future<TechnicianProfile> updateSettings({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  }) async {
    return await remoteDataSource.updateSettings(
      notificationsEnabled: notificationsEnabled,
      languageCode: languageCode,
      themeMode: themeMode,
      isOnline: isOnline,
    );
  }
}
