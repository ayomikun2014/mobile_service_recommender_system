import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'error_messages.dart';

/// App-wide safety net for errors that never reached a `try`/`catch`.
///
/// Two things used to reach the user raw:
///
/// * A build-time exception replaced the screen with Flutter's red
///   `ErrorWidget` — a wall of red with the exception text and the widget
///   stack printed on it.
/// * Supabase refreshes the access token on a background timer. With the
///   device offline that throws `AuthRetryableFetchException` from inside the
///   SDK, with no `await` of ours to catch it, so it surfaced as
///   `Unhandled Exception: ... Failed host lookup` and, in release, could take
///   the app down.
///
/// [install] routes both through [AppError] so the user sees a sentence and
/// the developer still gets the detail in the debug console.
class AppErrorGuard {
  const AppErrorGuard._();

  /// Call once, before `runApp`.
  static void install() {
    ErrorWidget.builder = _friendlyErrorWidget;

    final presentError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      // A dropped connection is not a bug worth a full dump — it would repeat
      // every time the auth token refresh retries.
      if (AppError.isTransient(details.exception)) {
        debugPrint('Ignoring transient error: ${details.exception}');
        return;
      }
      if (kDebugMode) {
        presentError?.call(details);
      } else {
        debugPrint('Unhandled framework error: ${details.exception}');
      }
    };

    // Uncaught asynchronous errors — including the Supabase token refresh
    // above. Returning true marks them handled so the app keeps running.
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      if (AppError.isTransient(error)) {
        debugPrint('Ignoring transient async error: $error');
      } else {
        debugPrint('Unhandled async error: $error');
        if (kDebugMode) debugPrintStack(stackTrace: stack);
      }
      return true;
    };
  }

  static Widget _friendlyErrorWidget(FlutterErrorDetails details) {
    // Still log it: hiding the red screen must not hide the cause from us.
    debugPrint('Build error replaced with friendly view: ${details.exception}');
    if (kDebugMode) debugPrintStack(stackTrace: details.stack);
    return _FriendlyErrorBox(error: details.exception);
  }
}

/// Drawn in place of a widget that threw while building.
///
/// Deliberately built from primitives — no `Scaffold`, `Material` or
/// `MediaQuery` — because this can be inserted anywhere in the tree, including
/// above `MaterialApp`, where those ancestors do not exist yet. [LimitedBox]
/// keeps it sane when the slot it fills has unbounded constraints.
class _FriendlyErrorBox extends StatelessWidget {
  const _FriendlyErrorBox({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LimitedBox(
        maxWidth: 400,
        maxHeight: 320,
        child: Container(
          width: double.infinity,
          color: const Color(0xFFF4F5F7),
          padding: const EdgeInsets.all(24),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 40,
                color: Color(0xFF9AA0A6),
              ),
              const SizedBox(height: 12),
              Text(
                AppError.headline(error),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3C4043),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppError.message(error),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5F6368),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
