import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';



import '../database/local_db.dart';



class LocalStorageService {

  LocalStorageService({SharedPreferences? prefs}) : _prefs = prefs;



  SharedPreferences? _prefs;



  static const String _keyOnboardingComplete = 'onboarding_complete';

  static const String _keyThemeMode = 'theme_mode';

  static const String _keyRecentSearches = 'recent_searches_list';



  Future<void> init() async {

    _prefs ??= await SharedPreferences.getInstance();

    await LocalDb.init();

  }



  SharedPreferences get prefs {

    final p = _prefs;

    if (p == null) {

      throw StateError('LocalStorageService not initialized. Call init() first.');

    }

    return p;

  }



  bool get isOnboardingComplete =>

      prefs.getBool(_keyOnboardingComplete) ?? false;



  Future<void> setOnboardingComplete(bool value) async {

    await prefs.setBool(_keyOnboardingComplete, value);

    await LocalDb.settings.put(_keyOnboardingComplete, value);

  }



  ThemeMode getThemeMode() {

    final stored = prefs.getString(_keyThemeMode) ??

        LocalDb.settings.get(_keyThemeMode) as String?;

    switch (stored) {

      case 'dark':

        return ThemeMode.dark;

      case 'light':

        return ThemeMode.light;

      default:

        return ThemeMode.system;

    }

  }



  Future<void> setThemeMode(ThemeMode mode) async {

    final value = switch (mode) {

      ThemeMode.dark => 'dark',

      ThemeMode.light => 'light',

      ThemeMode.system => 'system',

    };

    await prefs.setString(_keyThemeMode, value);

    await LocalDb.settings.put(_keyThemeMode, value);

  }



  List<String> getRecentSearches() {

    final fromHive = LocalDb.recentSearches.get(_keyRecentSearches);

    if (fromHive is List) {

      return fromHive.cast<String>();

    }

    return prefs.getStringList(_keyRecentSearches) ?? [];

  }



  Future<void> addRecentSearch(String query) async {

    final trimmed = query.trim();

    if (trimmed.isEmpty) return;

    final list = getRecentSearches()

      ..remove(trimmed)

      ..insert(0, trimmed);

    final capped = list.take(10).toList();

    await prefs.setStringList(_keyRecentSearches, capped);

    await LocalDb.recentSearches.put(_keyRecentSearches, capped);

  }



  Future<void> clearRecentSearches() async {

    await prefs.remove(_keyRecentSearches);

    await LocalDb.recentSearches.delete(_keyRecentSearches);

  }

}

