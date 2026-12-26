import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/review_model.dart';
import '../repositories/artisan_repository.dart';
import '../services/supabase_service.dart';

class ReviewRepository {
  ReviewRepository({
    SupabaseClient? client,
    required ArtisanRepository artisanRepository,
  }) : _client =
           client ??
           (SupabaseService.isDemoMode ? null : Supabase.instance.client),
       _artisanRepository = artisanRepository;

  final SupabaseClient? _client;
  final ArtisanRepository _artisanRepository;
  final Uuid _uuid = const Uuid();
  final List<ReviewModel> _demoReviews = [];

  Future<ReviewModel> createReview(ReviewModel review) async {
    final id = review.id.isEmpty ? _uuid.v4() : review.id;
    final model = ReviewModel(
      id: id,
      bookingId: review.bookingId,
      clientId: review.clientId,
      artisanId: review.artisanId,
      rating: review.rating,
      comment: review.comment,
      photos: review.photos,
      clientName: review.clientName,
      createdAt: DateTime.now(),
    );

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoReviews.add(model);
      await _recomputeArtisanRating(model.artisanId);
      return model;
    }

    await client.from('reviews').upsert(model.toMap());
    await _recomputeArtisanRating(model.artisanId);
    return model;
  }

  Future<void> _recomputeArtisanRating(String artisanId) async {
    List<ReviewModel> reviews;
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      reviews = _demoReviews.where((r) => r.artisanId == artisanId).toList();
    } else {
      final res = await client
          .from('reviews')
          .select()
          .eq('artisan_id', artisanId);
      reviews = (res as List)
          .map((d) => ReviewModel.fromMap(d, id: d['id']))
          .toList();
    }

    if (reviews.isEmpty) return;
    final avg =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
    await _artisanRepository.updateRatingAggregate(
      artisanId: artisanId,
      averageRating: double.parse(avg.toStringAsFixed(2)),
      reviewCount: reviews.length,
    );
  }

  Future<List<ReviewModel>> listForArtisan(String artisanId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoReviews.where((r) => r.artisanId == artisanId).toList();
    }
    final res = await client
        .from('reviews')
        .select()
        .eq('artisan_id', artisanId);
    return (res as List)
        .map((d) => ReviewModel.fromMap(d, id: d['id']))
        .toList();
  }
}
