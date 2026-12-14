import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class CheckSessionUseCase {
  final AuthRepository _repository;

  const CheckSessionUseCase(this._repository);

  Future<User?> execute() {
    return _repository.checkSession();
  }
}
