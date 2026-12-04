import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fx/motion.dart';
import '../../widgets/fx/soft_icon.dart';
import '../../widgets/fx/soft_illustration.dart';
import '../../widgets/fx/press_scale.dart';

/// Shown by [AuthGate] whenever there's no signed-in user. Sign-in itself
/// doesn't navigate anywhere on success — [AuthGate] reacts to
/// [authStateProvider] changing and swaps to [RootShell] on its own.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isSigningIn = false;

  Future<void> _handleSignIn() async {
    setState(() => _isSigningIn = true);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
    } on SignInCancelledException {
      // User backed out of the account picker — nothing to show.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SoftIllustration(icon: Icons.savings_rounded, size: 220).revealScale(),
                    const SizedBox(height: 28),
                    Text(
                      'Budget Tracker',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.8),
                    ).reveal(2),
                    const SizedBox(height: 10),
                    Text(
                      'Sign in to track your income and expenses, synced securely to your account.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                    ).reveal(3),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Feature(icon: Icons.donut_large_rounded, color: scheme.primary, label: 'Analytics'),
                        _Feature(icon: Icons.auto_awesome_rounded, color: money.warning, label: 'AI insights'),
                        _Feature(icon: Icons.cloud_done_rounded, color: money.income, label: 'Cloud sync'),
                      ],
                    ).reveal(4),
                    const SizedBox(height: 36),
                    PressScale(
                      onTap: _isSigningIn ? null : _handleSignIn,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: _isSigningIn
                                  ? SizedBox(
                                      key: const ValueKey('busy'),
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2.2, color: scheme.onPrimary),
                                    )
                                  : Container(
                                      key: const ValueKey('g'),
                                      width: 26,
                                      height: 26,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                      child: Text(
                                        'G',
                                        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800, fontSize: 15),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _isSigningIn ? 'Signing in…' : 'Continue with Google',
                              style: TextStyle(color: scheme.onPrimary, fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ).reveal(5),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline_rounded, size: 14, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Your data is private to your account — no one else can see it.',
                            textAlign: TextAlign.center,
                            style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ).reveal(6),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.color, required this.label});

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SoftIcon(icon: icon, color: color, size: 48),
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
