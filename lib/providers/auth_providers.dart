import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Live sign-in state. [AuthGate] watches this to decide whether to show
/// [LoginScreen] or [RootShell]; [firestoreServiceProvider] watches it to
/// know which user's `users/{uid}/...` subtree to read/write.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});
