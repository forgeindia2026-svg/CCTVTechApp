import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/fcm_notification_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorageService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorageService,
  });

  @override
  Future<User?> checkSession() async {
    try {
      final token = await secureStorageService.getToken();
      if (token != null && token.isNotEmpty) {
        final employeeId = await secureStorageService.read(key: AppConstants.userSessionKey);
        final name = await secureStorageService.read(key: AppConstants.userNameKey) ?? 'Technician';
        final id = await secureStorageService.read(key: AppConstants.userIdKey) ?? '';
        final email = await secureStorageService.read(key: AppConstants.userEmailKey) ?? '';
        if (employeeId != null) {
          FcmNotificationService().syncTokenWithBackend(id, userName: name);
          return User(
            id: id,
            employeeId: employeeId,
            name: name,
            email: email,
            role: 'TECHNICIAN',
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User> login({required String employeeId, required String password}) async {
    try {
      final userModel = await remoteDataSource.login(
        employeeId: employeeId,
        password: password,
      );

      if (userModel.token != null) {
        await secureStorageService.saveToken(userModel.token!);
      }
      await secureStorageService.write(
        key: AppConstants.userSessionKey,
        value: userModel.employeeId,
      );
      if (userModel.name.isNotEmpty) {
        await secureStorageService.write(
          key: AppConstants.userNameKey,
          value: userModel.name,
        );
        await secureStorageService.write(
          key: 'user_name',
          value: userModel.name,
        );
      }
      if (userModel.id.isNotEmpty) {
        await secureStorageService.write(
          key: AppConstants.userIdKey,
          value: userModel.id,
        );
        await secureStorageService.write(
          key: 'user_id',
          value: userModel.id,
        );
      }
      if (userModel.email.isNotEmpty) {
        await secureStorageService.write(
          key: AppConstants.userEmailKey,
          value: userModel.email,
        );
        await secureStorageService.write(
          key: 'user_email',
          value: userModel.email,
        );
      }
      await secureStorageService.write(
        key: 'user_role',
        value: userModel.role.isNotEmpty ? userModel.role : 'TECHNICIAN',
      );

      FcmNotificationService().syncTokenWithBackend(userModel.id, userName: userModel.name);

      return userModel;
    } on ServerException catch (e) {
      throw ServerException(message: e.message, code: e.code);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    // 1. Unregister FCM token from backend so device never receives calls after logout
    try {
      final userId = await secureStorageService.read(key: AppConstants.userIdKey) ?? await secureStorageService.read(key: 'user_id');
      await FcmNotificationService().unregisterTokenFromBackend(userId: userId);
    } catch (_) {}

    // 2. Clear local credentials
    await secureStorageService.deleteToken();
    await secureStorageService.delete(key: AppConstants.userSessionKey);
    await secureStorageService.delete(key: AppConstants.userNameKey);
    await secureStorageService.delete(key: AppConstants.userIdKey);
    await secureStorageService.delete(key: AppConstants.userEmailKey);
    await secureStorageService.delete(key: AppConstants.userPhoneKey);
  }

  @override
  Future<void> forgotPassword({required String employeeId}) async {
    await remoteDataSource.forgotPassword(employeeId: employeeId);
  }
}
