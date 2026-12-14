import 'package:flutter/foundation.dart';
import '../../domain/entities/user.dart';

@immutable
abstract class AuthState {
  const AuthState();
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthenticatedState extends AuthState {
  final User user;

  const AuthenticatedState(this.user);
}

class UnauthenticatedState extends AuthState {
  const UnauthenticatedState();
}

class LoginFailureState extends AuthState {
  final String errorMessage;

  const LoginFailureState(this.errorMessage);
}

class ForgotPasswordLoadingState extends AuthState {
  const ForgotPasswordLoadingState();
}

class ForgotPasswordSuccessState extends AuthState {
  const ForgotPasswordSuccessState();
}

class ForgotPasswordFailureState extends AuthState {
  final String errorMessage;

  const ForgotPasswordFailureState(this.errorMessage);
}
