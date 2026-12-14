import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> login({required String employeeId, required String password}) async {
    try {
      final response = await apiClient.post(
        '/auth/login',
        data: {
          'email': employeeId, // Passing employeeId as email/phone to backend
          'password': password,
        },
      );

      final responseData = response.data;
      if (responseData['success'] == true) {
        final data = responseData['data'];
        
        // We will store the token later in repository using data['token']
        // UserModel doesn't have token field yet, but we will pass it dynamically if needed 
        // or the repository can grab it. Wait, the repository needs the token to save it. 
        // Let's attach token to UserModel or return a Map. 
        // But the signature is Future<UserModel>.
        // Let's modify the AuthRepositoryImpl to get token from a Custom exception or we can add token to UserModel.
        
        return UserModel(
          id: (data['id'] ?? data['_id'] ?? '').toString(),
          employeeId: employeeId,
          name: (data['name'] ?? '').toString(),
          email: (data['email'] ?? employeeId).toString(),
          role: (data['role'] ?? 'TECHNICIAN').toString(),
          token: (responseData['token'] ?? data['token']) as String?,
        );
      } else {
        throw ServerException(message: responseData['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> forgotPassword({required String employeeId}) async {
    // Implement forgot password if backend supports it
  }
}
