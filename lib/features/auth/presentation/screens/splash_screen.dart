import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Dispatch check session event on splash mount
    context.read<AuthBloc>().add(const CheckSessionEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: SkColors.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: SkSpacing.paddingLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.asset(
                      'assets/images/sklogo1.jpeg',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/sklogo1.jpeg',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.security_rounded,
                          size: 72,
                          color: SkColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: SkSpacing.xl),
                Text(
                  l10n.splashTitle,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: SkColors.onPrimary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkSpacing.xs),
                Text(
                  l10n.splashSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: SkColors.onPrimary.withValues(alpha: 0.8),
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkSpacing.xxl),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(SkColors.onPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
