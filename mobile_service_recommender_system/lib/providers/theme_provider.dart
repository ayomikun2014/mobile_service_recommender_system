import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_storage_service.dart';
import 'core_providers.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) {
    final storage = ref.watch(localStorageServiceProvider);
    return ThemeModeNotifier(storage);
  },
);

/// Alias used by some screens / older imports.
final themeProvider = themeModeProvider;

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._storage) : super(ThemeMode.system) {
    _load();
  }

  final LocalStorageService _storage;

  Future<void> _load() async {
    await _storage.init();
    state = _storage.getThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _storage.setThemeMode(mode);
  }
}

final onboardingCompleteProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(localStorageServiceProvider);
  await storage.init();
  return storage.isOnboardingComplete;
});
