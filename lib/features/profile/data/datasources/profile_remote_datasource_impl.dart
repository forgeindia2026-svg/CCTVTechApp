import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/technician_profile.dart';
import '../models/technician_profile_model.dart';
import 'profile_remote_datasource.dart';

import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/constants/app_constants.dart';

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorageService;

  ProfileRemoteDataSourceImpl({
    required this.apiClient,
    required this.secureStorageService,
  });

  @override
  Future<TechnicianProfile> getProfileData() async {
    final storedEmail = await secureStorageService.read(key: AppConstants.userEmailKey);
    final storedSession = await secureStorageService.read(key: AppConstants.userSessionKey);
    final email = (storedEmail != null && storedEmail.isNotEmpty)
        ? storedEmail
        : ((storedSession != null && storedSession.contains('@')) ? storedSession : null);

    if (email == null || email.isEmpty) {
      throw const ServerException(message: 'User session not found. Please log in.');
    }

    try {
      final response = await apiClient.get('/auth/profile', queryParameters: {'email': email});
      final responseData = response.data;
      if (responseData['success'] == true && responseData['data'] != null) {
        return TechnicianProfileModel.fromJson(responseData['data']);
      }
      throw ServerException(message: responseData['message'] ?? 'Failed to load technician profile');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: 'Error fetching profile: ${e.toString()}');
    }
  }

  @override
  Future<TechnicianProfile> updateSettings({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  }) async {
    try {
      final sessionEmail = await secureStorageService.read(key: AppConstants.userSessionKey);
      final email = (sessionEmail != null && sessionEmail.isNotEmpty)
          ? sessionEmail
          : 'sarankumar5483@gmail.com';

      final data = <String, dynamic>{'email': email};
      if (notificationsEnabled != null) data['notificationsEnabled'] = notificationsEnabled;
      if (languageCode != null) data['languageCode'] = languageCode;
      if (themeMode != null) data['themeMode'] = themeMode;
      if (isOnline != null) data['isOnline'] = isOnline;

      final response = await apiClient.put('/auth/profile', data: data);
      final responseData = response.data;
      if (responseData['success'] == true && responseData['data'] != null) {
        return TechnicianProfileModel.fromJson(responseData['data']);
      } else {
        throw ServerException(message: responseData['message'] ?? 'Failed to update settings');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
