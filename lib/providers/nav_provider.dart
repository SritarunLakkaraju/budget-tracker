import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Index of the active bottom-nav tab in [RootShell]. A plain
/// [StateProvider] so any screen (e.g. Home's "See all" button) can jump
/// to another tab without pushing a duplicate route.
final currentTabIndexProvider = StateProvider<int>((ref) => 0);
