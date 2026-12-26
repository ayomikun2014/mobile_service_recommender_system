import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_config.dart';

/// Wraps Supabase & Firebase Messaging initialization and exposes demo mode status.
class SupabaseService {
  SupabaseService._();

  static bool _demoMode = false;
  static bool _initialized = false;

  /// True when Supabase is not configured or init failed — use in-memory demo data.
  static bool get isDemoMode => _demoMode;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase Flutter SDK and Firebase Core (for FCM push notifications).
  static Future<bool> initialize({String? url, String? anonKey}) async {
    if (_initialized) return _demoMode;

    final targetUrl = url ?? SupabaseConfig.supabaseUrl;
    final targetAnonKey = anonKey ?? SupabaseConfig.supabaseAnonKey;

    if (!SupabaseConfig.isConfigured && url == null) {
      debugPrint(
        'Supabase credentials not configured — starting in Demo Mode.',
      );
      _demoMode = true;
      _initialized = true;
      return true;
    }

    try {
      await Supabase.initialize(url: targetUrl, anonKey: targetAnonKey);
      _demoMode = false;
      debugPrint('Supabase initialized successfully!');
    } catch (e, st) {
      debugPrint(
        'Supabase initialization failed — enabling demo mode: $e\n$st',
      );
      _demoMode = true;
    }

    // Try initializing Firebase Core for FCM notifications
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      debugPrint('Firebase Core init for FCM notice: $e');
    }

    _initialized = true;
    return _demoMode;
  }

  static void forceDemoModeForTesting() {
    _demoMode = true;
    _initialized = true;
  }
}

/// Alias for backwards compatibility across existing code referencing FirebaseService.isDemoMode
class FirebaseService {
  FirebaseService._();
  static bool get isDemoMode => SupabaseService.isDemoMode;
  static bool get isInitialized => SupabaseService.isInitialized;
  static Future<bool> initialize({dynamic options}) =>
      SupabaseService.initialize();
  static void forceDemoModeForTesting() =>
      SupabaseService.forceDemoModeForTesting();
}
