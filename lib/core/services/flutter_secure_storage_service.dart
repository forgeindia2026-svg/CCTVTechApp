import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import 'secure_storage_service.dart';

class FlutterSecureStorageServiceImpl implements SecureStorageService {
  final FlutterSecureStorage _storage;

  FlutterSecureStorageServiceImpl({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  @override
  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) async {
    return await _storage.read(key: key);
  }

  @override
  Future<void> delete({required String key}) async {
    await _storage.delete(key: key);
  }

  @override
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  @override
  Future<void> saveToken(String token) async {
    await write(key: AppConstants.tokenKey, value: token);
  }

  @override
  Future<String?> getToken() async {
    return await read(key: AppConstants.tokenKey);
  }

  @override
  Future<void> deleteToken() async {
    await delete(key: AppConstants.tokenKey);
  }
}
