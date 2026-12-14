import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  Future<User> execute({required String employeeId, required String password}) {
    return _repository.login(employeeId: employeeId, password: password);
  }
}
