import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns whatever the backend threw into something a person can act on.
///
/// Raw errors used to reach the user verbatim — things like
/// `PostgrestException(message: new row violates row-level security policy…)`
/// or `SocketException: Failed host lookup`. The technical detail still goes to
/// the debug console; only the plain-English version is shown.
class AppError {
  const AppError._();

  static const String generic = 'Something went wrong. Please try again.';
  static const String offline =
      'No internet connection. Check your network and try again.';
  static const String timeout = 'The connection timed out. Please try again.';
  static const String sessionExpired =
      'Your session has expired. Please sign in again.';
  static const String unreachable =
      'We could not reach the server. Check your connection and try again.';

  /// The message to put in front of the user.
  static String message(Object? error) {
    if (error == null) return generic;
    debugPrint('AppError: $error');

    if (isOffline(error)) return offline;
    if (isTimeout(error)) return timeout;

    if (error is AuthException) return _auth(error);
    if (error is PostgrestException) return _postgrest(error);
    if (error is StorageException) return _storage(error);

    return _fromText(error.toString());
  }

  /// A short heading to pair with [message] in a full-screen error state.
  ///
  /// Kept separate so an error view can say "You are offline" above the
  /// explanation instead of repeating "Something went wrong" every time.
  static String headline(Object? error) {
    if (error == null) return 'Something went wrong';
    if (isOffline(error)) return 'You are offline';
    if (isTimeout(error)) return 'This is taking too long';
    if (isSessionExpired(error)) return 'Session expired';
    if (error is AuthRetryableFetchException) return 'Cannot reach the server';
    if (error is PostgrestException && error.code == '42501') {
      return 'Not allowed';
    }
    return 'Something went wrong';
  }

  // ---------------------------------------------------------------- network

  /// True when the failure is the device having no usable connection.
  static bool isOffline(Object? error) {
    if (error == null) return false;
    if (error is SocketException) return true;
    final t = error.toString().toLowerCase();
    return t.contains('failed host lookup') ||
        t.contains('network is unreachable') ||
        t.contains('no address associated') ||
        t.contains('connection refused') ||
        t.contains('connection closed') ||
        t.contains('connection reset') ||
        t.contains('clientexception') ||
        t.contains('socketexception');
  }

  static bool isTimeout(Object? error) {
    if (error == null) return false;
    if (error is TimeoutException) return true;
    final t = error.toString().toLowerCase();
    return t.contains('timed out') || t.contains('timeout');
  }

  static bool isSessionExpired(Object? error) {
    if (error is AuthInvalidJwtException) return true;
    if (error is AuthApiException) {
      const expired = {
        'refresh_token_not_found',
        'session_not_found',
        'session_expired',
        'bad_jwt',
      };
      if (expired.contains(error.code)) return true;
    }
    if (error is PostgrestException && error.code == 'PGRST301') return true;
    return error?.toString().toLowerCase().contains('jwt expired') ?? false;
  }

  /// True for failures that fix themselves — a dropped connection, a slow
  /// network, a retryable Supabase auth refresh, a 5xx from the backend.
  ///
  /// These must never sign the user out and never replace a working screen
  /// with an error state. Supabase refreshes the access token on a background
  /// timer, so with the device offline this fires over and over through no
  /// fault of the user.
  static bool isTransient(Object? error) {
    if (error == null) return false;
    if (error is AuthRetryableFetchException) return true;
    if (isOffline(error) || isTimeout(error)) return true;
    final status = error is AuthException
        ? error.statusCode
        : (error is PostgrestException ? error.code : null);
    final asInt = int.tryParse(status ?? '');
    return asInt != null && asInt >= 500;
  }

  // ------------------------------------------------------------------- auth

  static String _auth(AuthException e) {
    // Supabase could not reach the auth server at all. Nothing the user typed
    // is wrong, so do not blame their credentials.
    if (e is AuthRetryableFetchException) return unreachable;
    if (e is AuthSessionMissingException) return sessionExpired;
    if (e is AuthWeakPasswordException) {
      return 'Please choose a stronger password — mix letters, numbers and symbols.';
    }
    if (isSessionExpired(e)) return sessionExpired;

    final m = e.message.toLowerCase();

    if (m.contains('invalid login credentials')) {
      return 'Incorrect email or password.';
    }
    if (m.contains('email not confirmed')) {
      return 'Please confirm your email address, then sign in.';
    }
    if (m.contains('already registered') || m.contains('already exists')) {
      return 'An account with this email already exists. Try signing in.';
    }
    if (m.contains('password should be')) {
      return 'Your password is too short. Use at least 6 characters.';
    }
    if (m.contains('unable to validate email') || m.contains('invalid email')) {
      return 'That email address does not look right.';
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (m.contains('jwt') || m.contains('session')) return sessionExpired;
    if (m.contains('user not found')) {
      return 'We could not find an account with that email.';
    }
    return 'We could not complete that. Please try again.';
  }

  // -------------------------------------------------------------- database

  static String _postgrest(PostgrestException e) {
    switch (e.code) {
      case '23505': // unique_violation
        return 'That already exists.';
      case '23503': // foreign_key_violation
        return 'Something this depends on is missing. Please refresh and try again.';
      case '23502': // not_null_violation
        return 'Some required details are missing.';
      case '23514': // check_violation
      case '22P02': // invalid_text_representation, e.g. '' into a uuid column
        return 'Some of those details are not valid.';
      case '42501': // insufficient_privilege / RLS
        return 'You do not have permission to do that.';
      case '42P01': // undefined_table
      case '42703': // undefined_column
        // A schema mismatch. Nothing the user can act on, so do not show them
        // the column name.
        return generic;
      case 'PGRST116': // no rows where one was expected
        return 'We could not find that record.';
      case 'PGRST301':
        return sessionExpired;
    }
    return _fromText(e.message);
  }

  static String _storage(StorageException e) {
    final m = e.message.toLowerCase();
    if (m.contains('exceeded') || m.contains('too large')) {
      return 'That file is too large. Please choose a smaller one.';
    }
    if (m.contains('not found')) return 'That file could not be found.';
    if (m.contains('already exists')) {
      return 'A file with that name is already there.';
    }
    if (m.contains('unauthorized') ||
        m.contains('permission') ||
        m.contains('violates row-level')) {
      return 'You do not have permission to upload that.';
    }
    return 'Could not upload the file. Please try again.';
  }

  // ------------------------------------------------------------- last resort

  /// Recognises a few phrases that arrive as plain strings, and otherwise
  /// refuses to show raw backend text.
  static String _fromText(String raw) {
    final t = raw.toLowerCase();

    // Unmistakably backend phrasing, whatever else the string contains.
    if (t.contains('row-level security') || t.contains('permission denied')) {
      return 'You do not have permission to do that.';
    }
    if (t.contains('duplicate key')) return 'That already exists.';
    if (t.contains('jwt expired')) return sessionExpired;

    // Messages the app raises itself are already written for a person, so they
    // are kept as-is. This check has to come before the looser phrase matching
    // below, or a deliberate line like "Booking not found" gets flattened into
    // the generic record-not-found wording.
    final cleaned = raw.replaceFirst('Exception: ', '').trim();
    final looksTechnical =
        cleaned.contains('Exception') ||
        cleaned.contains('Error:') ||
        cleaned.contains('{') ||
        cleaned.contains('#0') ||
        cleaned.contains('http') ||
        cleaned.contains('(') ||
        cleaned.contains('null') ||
        cleaned.length > 140;
    if (cleaned.isNotEmpty && !looksTechnical) return cleaned;

    if (t.contains('not found')) return 'We could not find that record.';
    return generic;
  }
}
