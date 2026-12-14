import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/usecases/check_session_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final CheckSessionUseCase checkSessionUseCase;
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;

  AuthBloc({
    required this.checkSessionUseCase,
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.forgotPasswordUseCase,
  }) : super(const AuthInitialState()) {
    on<CheckSessionEvent>(_onCheckSession);
    on<LoginSubmittedEvent>(_onLoginSubmitted);
    on<LogoutRequestedEvent>(_onLogoutRequested);
    on<ForgotPasswordSubmittedEvent>(_onForgotPasswordSubmitted);
  }

  Future<void> _onCheckSession(
    CheckSessionEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      final user = await checkSessionUseCase.execute();
      if (user != null) {
        emit(AuthenticatedState(user));
      } else {
        emit(const UnauthenticatedState());
      }
    } catch (_) {
      emit(const UnauthenticatedState());
    }
  }

  Future<void> _onLoginSubmitted(
    LoginSubmittedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      final user = await loginUseCase.execute(
        employeeId: event.employeeId,
        password: event.password,
      );
      emit(AuthenticatedState(user));
    } on ServerException catch (e) {
      emit(LoginFailureState(e.message));
    } catch (e) {
      emit(LoginFailureState(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    await logoutUseCase.execute();
    emit(const UnauthenticatedState());
  }

  Future<void> _onForgotPasswordSubmitted(
    ForgotPasswordSubmittedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const ForgotPasswordLoadingState());
    try {
      await forgotPasswordUseCase.execute(employeeId: event.employeeId);
      emit(const ForgotPasswordSuccessState());
    } on ServerException catch (e) {
      emit(ForgotPasswordFailureState(e.message));
    } catch (e) {
      emit(ForgotPasswordFailureState(e.toString()));
    }
  }
}
