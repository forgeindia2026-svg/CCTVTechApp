abstract class SecureStorageService {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> clearAll();

  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> deleteToken();
}
