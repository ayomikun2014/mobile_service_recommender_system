import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';

/// The one place a failed load is shown to the user.
///
/// Screens used to render `Text('Could not load X: $e')`, which put the raw
/// `PostgrestException(...)` / `SocketException: Failed host lookup` text on
/// screen. Build this from the caught error instead — [ErrorView.from] does
/// the wording via [AppError].
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.compact = false,
  });

  /// Wording derived from a thrown error, so no screen has to interpret a
  /// backend exception itself.
  ErrorView.from(
    Object? error, {
    super.key,
    this.onRetry,
    this.compact = false,
  })  : title = AppError.headline(error),
        message = AppError.message(error);

  final String message;

  /// Defaults to "Something went wrong" when not given.
  final String? title;
  final VoidCallback? onRetry;

  /// Drops the icon and shrinks the padding, for use inside a card or list
  /// rather than as a whole-screen state.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!compact) ...[
              Icon(Icons.error_outline, size: 64, color: scheme.error),
              const SizedBox(height: 16),
            ],
            Text(
              title ?? 'Something went wrong',
              style: compact
                  ? AppTextStyles.titleSmall()
                  : AppTextStyles.titleLarge(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.bodyMedium(color: scheme.outline),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: compact ? 12 : 24),
              AppButton(label: 'Try again', onPressed: onRetry, expand: false),
            ],
          ],
        ),
      ),
    );
  }
}
