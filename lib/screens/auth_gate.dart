import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_providers.dart';
import 'auth/login_screen.dart';
import 'root_shell.dart';

/// The app's actual `home:` widget. Watches [authStateProvider] and shows
/// [LoginScreen] when signed out, [RootShell] when signed in — every
/// other screen in the app can assume it only ever runs for a signed-in
/// user.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) => user == null ? const LoginScreen() : const RootShell(),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        body: Center(child: Text('Something went wrong signing you in: $error')),
      ),
    );
  }
}
