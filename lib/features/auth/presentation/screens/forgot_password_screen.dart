import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_card.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _employeeIdController = TextEditingController();
  String? _employeeIdError;

  @override
  void dispose() {
    _employeeIdController.dispose();
    super.dispose();
  }

  void _onSendResetPressed(AppLocalizations l10n) {
    setState(() {
      _employeeIdError = null;
    });

    final empId = _employeeIdController.text.trim();
    if (empId.isEmpty) {
      setState(() {
        _employeeIdError = l10n.invalidEmployeeId;
      });
      return;
    }

    context.read<AuthBloc>().add(
          ForgotPasswordSubmittedEvent(employeeId: empId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.forgotPasswordTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: SkSpacing.paddingLg,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AuthCard(
                child: BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is ForgotPasswordFailureState) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.errorMessage),
                          backgroundColor: SkColors.error,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is ForgotPasswordSuccessState) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 64,
                            color: SkColors.success,
                          ),
                          const SizedBox(height: SkSpacing.md),
                          Text(
                            l10n.resetSuccessTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: SkSpacing.xs),
                          Text(
                            l10n.resetSuccessMessage,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: SkColors.onSurfaceVariant,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: SkSpacing.xl),
                          SizedBox(
                            width: double.infinity,
                            child: SkButton(
                              text: l10n.backToLogin,
                              onPressed: () => context.pop(),
                            ),
                          ),
                        ],
                      );
                    }

                    final isLoading = state is ForgotPasswordLoadingState;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.forgotPasswordTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: SkSpacing.xs),
                        Text(
                          l10n.forgotPasswordSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: SkColors.onSurfaceVariant,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: SkSpacing.xl),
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
                        const SizedBox(height: SkSpacing.xl),
                        SizedBox(
                          width: double.infinity,
                          child: SkButton(
                            text: l10n.sendResetLink,
                            isLoading: isLoading,
                            onPressed: isLoading ? null : () => _onSendResetPressed(l10n),
                          ),
                        ),
                        const SizedBox(height: SkSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: SkButton(
                            text: l10n.backToLogin,
                            isOutlined: true,
                            onPressed: () => context.pop(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
