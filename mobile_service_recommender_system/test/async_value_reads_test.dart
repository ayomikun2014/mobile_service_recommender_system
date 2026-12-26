import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// `AsyncValue.value` rethrows when the provider is in its error state.
///
/// That is what crashed the app offline: Supabase failed to refresh the access
/// token, `chatThreadsProvider` went to `AsyncError`, and
/// `unreadMessageCountProvider` read `.value` on it during build — turning a
/// dropped connection into `Unhandled Exception: AuthRetryableFetchException`
/// on every frame. `.valueOrNull` yields null instead, so the badge just shows
/// nothing until the network comes back.
void main() {
  group('AsyncValue.value is a trap', () {
    final failed = AsyncValue<int>.error(
      Exception('offline'),
      StackTrace.empty,
    );

    test('.value rethrows on an errored provider', () {
      expect(() => failed.value, throwsException);
    });

    test('.valueOrNull does not', () {
      expect(failed.valueOrNull, isNull);
    });
  });

  test('no widget or provider reads .value off an async provider', () {
    // Providers whose state is an AsyncValue. Reading `.value` on any of these
    // puts an exception on the build path.
    const asyncProviders = [
      'authStateProvider',
      'artisanReviewsProvider',
      'artisanPortfolioProvider',
      'favoriteArtisanIdsProvider',
      '_participantNameProvider',
      'chatThreadsProvider',
      'chatMessagesProvider',
      'artisanListProvider',
      'allCategoriesProvider',
      'adminStatsProvider',
    ];
    final unsafe = RegExp(r'\)\.value(?![A-Za-z])');

    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (!line.contains('ref.read(') && !line.contains('ref.watch(')) {
          continue;
        }
        if (!asyncProviders.any(line.contains)) continue;
        if (unsafe.hasMatch(line)) {
          offenders.add('${entity.path}:${i + 1}  ${line.trim()}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Use .valueOrNull — .value rethrows when the provider errored:\n'
          '${offenders.join('\n')}',
    );
  });
}
