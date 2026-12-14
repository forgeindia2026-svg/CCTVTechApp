import 'package:flutter/foundation.dart';

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class CheckSessionEvent extends AuthEvent {
  const CheckSessionEvent();
}

class LoginSubmittedEvent extends AuthEvent {
  final String employeeId;
  final String password;

  const LoginSubmittedEvent({
    required this.employeeId,
    required this.password,
  });
}

class LogoutRequestedEvent extends AuthEvent {
  const LogoutRequestedEvent();
}

class ForgotPasswordSubmittedEvent extends AuthEvent {
  final String employeeId;

  const ForgotPasswordSubmittedEvent({
    required this.employeeId,
  });
}
