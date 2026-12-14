import '../repositories/auth_repository.dart';

class ForgotPasswordUseCase {
  final AuthRepository _repository;

  const ForgotPasswordUseCase(this._repository);

  Future<void> execute({required String employeeId}) {
    return _repository.forgotPassword(employeeId: employeeId);
  }
}
