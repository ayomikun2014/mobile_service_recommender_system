import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../models/artisan_model.dart';
import '../services/demo_data.dart';
import '../services/supabase_service.dart';

class ArtisanSearchFilters {
  const ArtisanSearchFilters({
    this.query,
    this.categoryId,
    this.minRating,
    this.maxPrice,
    this.availableOnly = false,
    this.status = AppConstants.artisanStatusApproved,
  });

  final String? query;
  final String? categoryId;
  final double? minRating;
  final double? maxPrice;
  final bool availableOnly;
  final String status;

  ArtisanSearchFilters copyWith({
    String? query,
    String? categoryId,
    double? minRating,
    double? maxPrice,
    bool? availableOnly,
    String? status,
  }) {
    return ArtisanSearchFilters(
      query: query ?? this.query,
      categoryId: categoryId ?? this.categoryId,
      minRating: minRating ?? this.minRating,
      maxPrice: maxPrice ?? this.maxPrice,
      availableOnly: availableOnly ?? this.availableOnly,
      status: status ?? this.status,
    );
  }
}

class ArtisanRepository {
  ArtisanRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final List<ArtisanModel> _demoArtisans = List.from(DemoData.artisans);

  Future<ArtisanModel?> getById(String artisanId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      try {
        return _demoArtisans.firstWhere((a) => a.userId == artisanId);
      } catch (_) {
        return null;
      }
    }
    final res = await client
        .from('artisans')
        .select()
        .eq('id', artisanId)
        .maybeSingle();
    if (res == null) return null;
    return ArtisanModel.fromMap(res, id: res['id'] ?? artisanId);
  }

  Future<ArtisanModel?> getByUserId(String userId) => getById(userId);

  Future<ArtisanModel> create(ArtisanModel artisan) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoArtisans.add(artisan);
      return artisan;
    }
    await client.from('artisans').upsert(artisan.toMap());
    return artisan;
  }

  Future<void> update(ArtisanModel artisan) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoArtisans.indexWhere((a) => a.userId == artisan.userId);
      if (idx >= 0) _demoArtisans[idx] = artisan;
      return;
    }
    await client
        .from('artisans')
        .update(artisan.toMap())
        .eq('id', artisan.userId);
  }

  Future<void> delete(String artisanId) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoArtisans.removeWhere((a) => a.userId == artisanId);
      return;
    }
    await client.from('artisans').delete().eq('id', artisanId);
  }

  Future<void> approve(String id) =>
      _setStatus(id, AppConstants.artisanStatusApproved);

  Future<void> suspend(String id) =>
      _setStatus(id, AppConstants.artisanStatusSuspended);

  /// Toggles whether the artisan accepts new bookings. Read by the client
  /// listings in both apps.
  /// Saves the artisan's service list. Stored as JSON on `artisans.services`.
  Future<void> updateServices(String id, List<ServiceItem> services) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoArtisans.indexWhere((a) => a.userId == id);
      if (idx >= 0) {
        _demoArtisans[idx] = _demoArtisans[idx].copyWith(services: services);
      }
      return;
    }
    await client
        .from('artisans')
        .update({
          'services': services.map((s) => s.toMap()).toList(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> setAvailability(String id, bool available) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoArtisans.indexWhere((a) => a.userId == id);
      if (idx >= 0) {
        _demoArtisans[idx] = _demoArtisans[idx].copyWith(
          isAvailable: available,
        );
      }
      return;
    }
    await client
        .from('artisans')
        .update({
          'is_available': available,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> _setStatus(String id, String status) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoArtisans.indexWhere((a) => a.userId == id);
      if (idx >= 0) {
        _demoArtisans[idx] = _demoArtisans[idx].copyWith(
          status: status,
          isApproved: status == AppConstants.artisanStatusApproved,
        );
      }
      return;
    }
    // The shared table has no `is_approved` column — approval is the status.
    await client
        .from('artisans')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<List<ArtisanModel>> listAll({ArtisanSearchFilters? filters}) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _applyFilters(_demoArtisans, filters);
    }
    var query = client.from('artisans').select();
    final f = filters;
    if (f != null) {
      if (f.status.isNotEmpty) {
        query = query.eq('status', f.status);
      }
      if (f.availableOnly) {
        query = query.eq('is_available', true);
      }
    }
    final res = await query;
    final list = (res as List)
        .map((d) => ArtisanModel.fromMap(d, id: d['id']))
        .toList();
    return _applyFilters(list, filters);
  }

  List<ArtisanModel> _applyFilters(
    List<ArtisanModel> list,
    ArtisanSearchFilters? filters,
  ) {
    if (filters == null) return list;
    return list.where((a) {
      if (filters.status.isNotEmpty && a.status != filters.status) {
        return false;
      }
      if (filters.availableOnly && !a.isAvailable) return false;
      if (filters.categoryId != null &&
          !a.categories.contains(filters.categoryId)) {
        return false;
      }
      if (filters.minRating != null && a.averageRating < filters.minRating!) {
        return false;
      }
      if (filters.maxPrice != null && a.basePrice > filters.maxPrice!) {
        return false;
      }
      if (filters.query != null && filters.query!.trim().isNotEmpty) {
        final q = filters.query!.toLowerCase();
        final haystack = '${a.businessName} ${a.description} ${a.address}'
            .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  Stream<List<ArtisanModel>> watchApproved() {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return Stream.value(
        _demoArtisans
            .where((a) => a.status == AppConstants.artisanStatusApproved)
            .toList(),
      );
    }
    return client
        .from('artisans')
        .stream(primaryKey: ['id'])
        .eq('status', AppConstants.artisanStatusApproved)
        .map(
          (list) =>
              list.map((d) => ArtisanModel.fromMap(d, id: d['id'])).toList(),
        );
  }

  Future<void> updateRatingAggregate({
    required String artisanId,
    required double averageRating,
    required int reviewCount,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoArtisans.indexWhere((a) => a.userId == artisanId);
      if (idx >= 0) {
        _demoArtisans[idx] = _demoArtisans[idx].copyWith(
          averageRating: averageRating,
          totalReviews: reviewCount,
        );
      }
      return;
    }
    await client
        .from('artisans')
        .update({
          'rating_avg': averageRating,
          'rating_count': reviewCount,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', artisanId);
  }
}
