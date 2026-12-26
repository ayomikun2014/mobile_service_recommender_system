import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/review_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/widgets/rating_stars.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class ReviewFormScreen extends ConsumerStatefulWidget {
  const ReviewFormScreen({super.key, required this.artisanId});

  final String artisanId;

  @override
  ConsumerState<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends ConsumerState<ReviewFormScreen> {
  final _comment = TextEditingController();
  double _rating = 4;
  bool _loading = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final me = ref.read(authStateProvider).valueOrNull;
    final messenger = ScaffoldMessenger.of(context);
    if (me == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please sign in to leave a review.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      // Saves to the shared `reviews` table and recomputes the artisan's
      // rating, so the score updates in both apps.
      await ref
          .read(reviewRepositoryProvider)
          .createReview(
            ReviewModel(
              id: '',
              bookingId: '',
              clientId: me.uid,
              artisanId: widget.artisanId,
              clientName: me.fullName,
              rating: _rating.round(),
              comment: _comment.text.trim(),
              createdAt: DateTime.now(),
            ),
          );

      if (!mounted) return;
      context.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Thank you for your review')),
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Could not save review: ${AppError.message(e)}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final artisan = ref.watch(artisanByIdProvider(widget.artisanId));

    return Scaffold(
      appBar: AppBar(title: const Text('Write a review')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (artisan != null)
              Text(
                'Rate ${artisan.name}',
                style: AppTextStyles.headlineSmall(),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = star.toDouble()),
                  icon: Icon(
                    _rating >= star ? Icons.star_rounded : Icons.star_outline,
                    size: 36,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }),
            ),
            Center(child: RatingStars(rating: _rating)),
            const SizedBox(height: 24),
            AppTextField(
              controller: _comment,
              label: 'Comment (optional)',
              maxLines: 4,
            ),
            const Spacer(),
            AppButton(
              label: 'Submit review',
              isLoading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
