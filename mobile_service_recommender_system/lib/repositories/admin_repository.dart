import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/complaint_model.dart';
import '../models/user_model.dart';
import '../services/demo_data.dart';
import '../services/supabase_service.dart';
import 'user_repository.dart';

class AdminStats {
  const AdminStats({
    required this.totalUsers,
    required this.totalArtisans,
    required this.totalBookings,
    required this.openComplaints,
    this.totalRevenue = 0,
  });

  final int totalUsers;
  final int totalArtisans;
  final int totalBookings;
  final int openComplaints;

  /// Settled money across the platform.
  final double totalRevenue;
}

class AdminRepository {
  AdminRepository({
    SupabaseClient? client,
    required UserRepository userRepository,
  }) : _client =
           client ??
           (SupabaseService.isDemoMode ? null : Supabase.instance.client),
       _userRepository = userRepository;

  final SupabaseClient? _client;
  final UserRepository _userRepository;
  final Uuid _uuid = const Uuid();
  final List<ComplaintModel> _demoComplaints = [];

  Future<AdminStats> fetchStats() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return AdminStats(
        totalUsers: 3,
        totalArtisans: DemoData.artisans.length,
        totalBookings: 2,
        openComplaints: _demoComplaints.where((c) => c.status == 'open').length,
        totalRevenue: 0,
      );
    }

    final users = await client.from('users').count();
    final artisans = await client.from('artisans').count();
    final bookings = await client.from('bookings').count();
    final complaints = await client
        .from('complaints')
        .count(CountOption.exact)
        .eq('status', 'open');

    // Revenue is what has actually been settled, not what was quoted.
    double revenue = 0;
    try {
      final paid = await client
          .from('bookings')
          .select('final_cost, price')
          .eq('payment_status', 'paid');
      for (final row in (paid as List)) {
        final amount = (row['final_cost'] ?? row['price']) as num?;
        revenue += amount?.toDouble() ?? 0;
      }
    } catch (e) {
      debugPrint('Could not total revenue: $e');
    }

    return AdminStats(
      totalUsers: users,
      totalArtisans: artisans,
      totalBookings: bookings,
      openComplaints: complaints,
      totalRevenue: revenue,
    );
  }

  Future<List<UserModel>> listUsers({String? role}) async {
    if (role != null) {
      return _userRepository.listByRole(role);
    }
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return [];
    }
    final res = await client.from('users').select();
    return (res as List).map((d) => UserModel.fromMap(d, id: d['id'])).toList();
  }

  Future<void> setUserRole(String userId, String role) async {
    final user = await _userRepository.getById(userId);
    if (user == null) return;
    await _userRepository.update(user.copyWith(role: role));
  }

  Future<ComplaintModel> fileComplaint(ComplaintModel complaint) async {
    final id = complaint.id.isEmpty ? _uuid.v4() : complaint.id;
    final model = ComplaintModel(
      id: id,
      reporterId: complaint.reporterId,
      reporterName: complaint.reporterName,
      againstUserId: complaint.againstUserId,
      subject: complaint.subject,
      description: complaint.description,
      status: 'open',
      createdAt: DateTime.now(),
    );
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoComplaints.add(model);
      return model;
    }
    await client.from('complaints').upsert(model.toMap());
    return model;
  }

  Future<List<ComplaintModel>> listComplaints({String? status}) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      if (status == null) return List.from(_demoComplaints);
      return _demoComplaints.where((c) => c.status == status).toList();
    }
    var query = client.from('complaints').select();
    if (status != null) {
      query = query.eq('status', status);
    }
    final res = await query.order('created_at', ascending: false);
    return (res as List)
        .map((d) => ComplaintModel.fromMap(d, id: d['id']))
        .toList();
  }

  Future<void> resolveComplaint(String id) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoComplaints.indexWhere((c) => c.id == id);
      if (idx >= 0) {
        final c = _demoComplaints[idx];
        _demoComplaints[idx] = ComplaintModel(
          id: c.id,
          reporterId: c.reporterId,
          reporterName: c.reporterName,
          againstUserId: c.againstUserId,
          subject: c.subject,
          description: c.description,
          status: 'resolved',
          createdAt: c.createdAt,
          resolvedAt: DateTime.now(),
        );
      }
      return;
    }
    await client
        .from('complaints')
        .update({
          'status': 'resolved',
          'resolved_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> publishAnnouncement({
    required String title,
    required String body,
    required String adminId,
  }) async {
    final id = _uuid.v4();
    final data = {
      'id': id,
      'title': title,
      'body': body,
      'admin_id': adminId,
      'created_at': DateTime.now().toIso8601String(),
      'audience': 'all',
    };
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) return;
    await client.from('announcements').insert(data);
  }
}
