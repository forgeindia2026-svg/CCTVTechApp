import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/error/exceptions.dart';
import 'package:sktechapp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sktechapp/features/auth/data/models/user_model.dart';

class _MockAuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  static const String _mockEmpId = 'TECH-24058';
  static const String _mockPass = 'admin123';

  @override
  Future<UserModel> login({required String employeeId, required String password}) async {
    final normalizedInput = employeeId.trim().toUpperCase();
    if (normalizedInput == _mockEmpId && password == _mockPass) {
      return const UserModel(
        id: 'usr_24058',
        employeeId: 'TECH-24058',
        name: 'Alex Vance',
        email: 'alex.vance@sktechnology.com',
        role: 'Senior CCTV Field Technician',
      );
    }
    throw const ServerException(message: 'Invalid Employee ID or password.', code: '401');
  }

  @override
  Future<void> forgotPassword({required String employeeId}) async {
    if (employeeId.trim().isEmpty) {
      throw const ServerException(message: 'Employee ID is required.');
    }
  }
}

void main() {
  group('Auth Unit Tests', () {
    late _MockAuthRemoteDataSourceImpl dataSource;

    setUp(() {
      dataSource = _MockAuthRemoteDataSourceImpl();
    });

    test('Login success with valid demo credentials', () async {
      final userModel = await dataSource.login(
        employeeId: 'TECH-24058',
        password: 'admin123',
      );

      expect(userModel.employeeId, 'TECH-24058');
      expect(userModel.id, 'usr_24058');
    });

    test('Login failure with invalid credentials', () async {
      expect(
        () => dataSource.login(
          employeeId: 'TECH-24058',
          password: 'wrongpassword',
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('Login failure with empty employee ID', () async {
      expect(
        () => dataSource.login(
          employeeId: '',
          password: 'admin123',
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('Forgot password success with valid employee ID', () async {
      await expectLater(
        dataSource.forgotPassword(employeeId: 'TECH-24058'),
        completes,
      );
    });

    test('Forgot password failure with empty employee ID', () async {
      expect(
        () => dataSource.forgotPassword(employeeId: ''),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
