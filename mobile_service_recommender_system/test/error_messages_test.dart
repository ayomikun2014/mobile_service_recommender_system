import 'dart:async';
import 'dart:io';

import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Backend text used to reach the user verbatim. Nothing technical should
/// survive this translation.
void main() {
  group('network', () {
    test('no connection', () {
      expect(
        AppError.message(const SocketException('Failed host lookup')),
        AppError.offline,
      );
    });
    test('host lookup failure arriving as plain text', () {
      expect(
        AppError.message(
          'Failed host lookup: your-project-ref.supabase.co',
        ),
        AppError.offline,
      );
    });
    test('timeout', () {
      expect(AppError.message(TimeoutException('x')), AppError.timeout);
    });
  });

  group('auth', () {
    String msg(String m) => AppError.message(AuthException(m));

    test('wrong password', () {
      expect(msg('Invalid login credentials'), 'Incorrect email or password.');
    });
    test('unconfirmed email', () {
      expect(
        msg('Email not confirmed'),
        'Please confirm your email address, then sign in.',
      );
    });
    test('duplicate account', () {
      expect(
        msg('User already registered'),
        'An account with this email already exists. Try signing in.',
      );
    });
    test('weak password', () {
      expect(
        msg('Password should be at least 6 characters'),
        'Your password is too short. Use at least 6 characters.',
      );
    });
    test('rate limited', () {
      expect(
        msg('Email rate limit exceeded'),
        'Too many attempts. Please wait a moment and try again.',
      );
    });
  });

  group('database', () {
    String msg(String code, [String m = 'boom']) =>
        AppError.message(PostgrestException(message: m, code: code));

    test('duplicate row', () => expect(msg('23505'), 'That already exists.'));
    test(
      'permission denied',
      () => expect(msg('42501'), 'You do not have permission to do that.'),
    );
    test(
      'missing row',
      () => expect(msg('PGRST116'), 'We could not find that record.'),
    );
    test(
      'expired session',
      () => expect(msg('PGRST301'), AppError.sessionExpired),
    );
  });

  group('nothing technical leaks', () {
    const noisy = [
      'PostgrestException(message: new row violates row-level security policy '
          'for table "notifications", code: 42501, details: null, hint: null)',
      'Exception: FormatException: Unexpected character (at line 1)',
      'Instance of \'_ClientSocketException\'',
      '#0      _rootRunUnary (dart:async/zone.dart:1399:47)',
      'null',
    ];

    for (final raw in noisy) {
      test('"${raw.substring(0, raw.length > 34 ? 34 : raw.length)}…"', () {
        final out = AppError.message(raw);
        expect(out.contains('Exception'), isFalse, reason: out);
        expect(out.contains('#0'), isFalse, reason: out);
        expect(out.contains('{'), isFalse, reason: out);
        expect(out.trim().isNotEmpty, isTrue);
      });
    }

    test('a null error still gives a sentence', () {
      expect(AppError.message(null), AppError.generic);
    });
  });

  group('our own wording is preserved', () {
    test('a short message we wrote survives intact', () {
      expect(
        AppError.message(Exception('Booking not found')),
        'Booking not found',
      );
    });
  });

  group('offline token refresh', () {
    // The exact failure from the crash log: Supabase refreshes the access
    // token on a background timer and the device has no network.
    final retryable = AuthRetryableFetchException(
      message:
          'ClientException with SocketException: Failed host lookup: '
          "'your-project-ref.supabase.co' (OS Error: No address associated "
          'with hostname, errno = 7)',
    );

    test('reads as a connection problem, not a login problem', () {
      final out = AppError.message(retryable);
      expect(out, AppError.offline);
      expect(out.contains('supabase.co'), isFalse);
      expect(out.contains('errno'), isFalse);
    });

    test('is transient, so it must not sign the user out', () {
      expect(AppError.isTransient(retryable), isTrue);
      expect(AppError.isOffline(retryable), isTrue);
    });

    test('a retryable failure with no socket detail still stays neutral', () {
      final bare = AuthRetryableFetchException(statusCode: '503');
      expect(AppError.message(bare), AppError.unreachable);
      expect(AppError.isTransient(bare), isTrue);
    });

    test('a wrong password is NOT transient', () {
      final wrong = AuthException('Invalid login credentials');
      expect(AppError.isTransient(wrong), isFalse);
    });

    test('a server fault is transient', () {
      expect(
        AppError.isTransient(PostgrestException(message: 'boom', code: '500')),
        isTrue,
      );
    });
  });

  group('headlines', () {
    test('offline', () {
      expect(AppError.headline(const SocketException('x')), 'You are offline');
    });
    test('permission', () {
      expect(
        AppError.headline(PostgrestException(message: 'x', code: '42501')),
        'Not allowed',
      );
    });
    test('anything else falls back', () {
      expect(AppError.headline(Exception('x')), 'Something went wrong');
    });
  });

  group('schema faults are not something a user can fix', () {
    test('missing column says nothing about columns', () {
      final out = AppError.message(
        PostgrestException(
          message: "column bookings.reschedule_note does not exist",
          code: '42703',
        ),
      );
      expect(out, AppError.generic);
    });

    test('empty string into a uuid column', () {
      final out = AppError.message(
        PostgrestException(
          message: 'invalid input syntax for type uuid: ""',
          code: '22P02',
        ),
      );
      expect(out, 'Some of those details are not valid.');
    });
  });

  group('storage', () {
    test('an RLS rejection on upload is phrased as permission', () {
      expect(
        AppError.message(
          const StorageException('new row violates row-level security policy'),
        ),
        'You do not have permission to upload that.',
      );
    });
  });
}
