import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String employeeId, required String password});
  Future<void> forgotPassword({required String employeeId});
}
