import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';

import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_header.dart';
import '../widgets/password_field.dart';
import '../widgets/remember_me_checkbox.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = false;
  String? _employeeIdError;
  String? _passwordError;

  @override
  void dispose() {
    _employeeIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }



  void _onLoginPressed(AppLocalizations l10n) {
    setState(() {
      _employeeIdError = null;
      _passwordError = null;
    });

    final empId = _employeeIdController.text.trim();
    final password = _passwordController.text;

    bool isValid = true;
    if (empId.isEmpty) {
      _employeeIdError = l10n.invalidEmployeeId;
      isValid = false;
    }

    if (password.length < 6) {
      _passwordError = l10n.invalidPassword;
      isValid = false;
    }

    if (isValid) {
      context.read<AuthBloc>().add(
            LoginSubmittedEvent(
              employeeId: empId,
              password: password,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is LoginFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage.isNotEmpty ? state.errorMessage : l10n.invalidCredentials),
                  backgroundColor: SkColors.error,
                ),
              );
            }
          },
          child: Center(
            child: SingleChildScrollView(
              padding: SkSpacing.paddingLg,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AuthCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AuthHeader(
                        title: l10n.welcomeBack,
                        subtitle: l10n.loginSubtitle,
                      ),
                      const SizedBox(height: SkSpacing.md),


                      SkTextField(
                        labelText: l10n.employeeIdLabel,
                        hintText: l10n.employeeIdHint,
                        controller: _employeeIdController,
                        errorText: _employeeIdError,
                        prefixIcon: const Icon(
                          Icons.badge_outlined,
                          color: SkColors.secondary,
                        ),
                      ),
                      const SizedBox(height: SkSpacing.md),
                      PasswordField(
                        labelText: l10n.passwordLabel,
                        hintText: l10n.passwordHint,
                        controller: _passwordController,
                        errorText: _passwordError,
                      ),
                      const SizedBox(height: SkSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RememberMeCheckbox(
                            value: _rememberMe,
                            label: l10n.rememberMe,
                            onChanged: (val) {
                              setState(() {
                                _rememberMe = val ?? false;
                              });
                            },
                          ),
                          GestureDetector(
                            onTap: () {
                              context.push(AppRoutes.forgotPassword);
                            },
                            child: Text(
                              l10n.forgotPassword,
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: SkColors.tertiary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.xl),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is AuthLoadingState;
                          return SizedBox(
                            width: double.infinity,
                            child: SkButton(
                              text: l10n.loginButton,
                              isLoading: isLoading,
                              onPressed: isLoading ? null : () => _onLoginPressed(l10n),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: SkSpacing.lg),
                      Text(
                        l10n.supportText,
                        style: Theme.of(context).textTheme.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
