import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> checkSession();
  Future<User> login({required String employeeId, required String password});
  Future<void> logout();
  Future<void> forgotPassword({required String employeeId});
}
