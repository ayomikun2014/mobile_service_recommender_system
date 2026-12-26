import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/services/supabase_service.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

enum _Report { bookings, users, artisans }

/// Builds real CSV exports from the shared tables and writes them to the
/// device, rather than the placeholder that only showed a snackbar.
class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  _Report? _busy;

  String _csvCell(dynamic value) {
    final text = (value ?? '').toString().replaceAll('"', '""');
    return '"$text"';
  }

  String _toCsv(List<String> headers, List<List<dynamic>> rows) {
    final buffer = StringBuffer()..writeln(headers.map(_csvCell).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(_csvCell).join(','));
    }
    return buffer.toString();
  }

  Future<void> _export(_Report report) async {
    setState(() => _busy = report);
    try {
      if (SupabaseService.isDemoMode) {
        throw Exception('Reports need a live connection.');
      }
      final client = Supabase.instance.client;

      late String csv;
      late String filename;

      switch (report) {
        case _Report.bookings:
          final since = DateTime.now()
              .subtract(const Duration(days: 30))
              .toIso8601String();
          final res = await client
              .from('bookings')
              .select(
                'id,client_name,artisan_name,trade,status,price,final_cost,date_time,created_at',
              )
              .gte('created_at', since)
              .order('created_at', ascending: false);
          csv = _toCsv(
            [
              'Booking id',
              'Client',
              'Artisan',
              'Trade',
              'Status',
              'Quoted',
              'Final cost',
              'Scheduled',
              'Created',
            ],
            [
              for (final r in (res as List))
                [
                  r['id'],
                  r['client_name'],
                  r['artisan_name'],
                  r['trade'],
                  r['status'],
                  r['price'],
                  r['final_cost'],
                  r['date_time'],
                  r['created_at'],
                ],
            ],
          );
          filename = 'bookings_last_30_days';
          break;

        case _Report.users:
          final res = await client
              .from('users')
              .select('id,full_name,email,phone,role,created_at')
              .order('created_at', ascending: false);
          csv = _toCsv(
            ['User id', 'Name', 'Email', 'Phone', 'Role', 'Joined'],
            [
              for (final r in (res as List))
                [
                  r['id'],
                  r['full_name'],
                  r['email'],
                  r['phone'],
                  r['role'],
                  r['created_at'],
                ],
            ],
          );
          filename = 'user_growth';
          break;

        case _Report.artisans:
          final res = await client
              .from('artisans')
              .select(
                'id,business_name,trade,status,rating_avg,rating_count,total_bookings,completed_bookings,total_earnings',
              )
              .order('rating_avg', ascending: false);
          csv = _toCsv(
            [
              'Artisan id',
              'Business',
              'Trade',
              'Status',
              'Rating',
              'Reviews',
              'Bookings',
              'Completed',
              'Earnings',
            ],
            [
              for (final r in (res as List))
                [
                  r['id'],
                  r['business_name'],
                  r['trade'],
                  r['status'],
                  r['rating_avg'],
                  r['rating_count'],
                  r['total_bookings'],
                  r['completed_bookings'],
                  r['total_earnings'],
                ],
            ],
          );
          filename = 'artisan_performance';
          break;
      }

      final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/${filename}_$stamp.csv');
      await file.writeAsString(csv);

      final rowCount = csv.trim().split('\n').length - 1;
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Export ready'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$rowCount row(s) written.'),
              const SizedBox(height: 12),
              Text('Saved to:', style: AppTextStyles.titleSmall()),
              const SizedBox(height: 4),
              SelectableText(file.path, style: AppTextStyles.bodySmall()),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Export failed: '
                '${AppError.message(e)}',
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Export reports', style: AppTextStyles.titleLarge()),
          const SizedBox(height: 12),
          _ReportTile(
            title: 'Bookings summary',
            subtitle: 'CSV - last 30 days',
            icon: Icons.download_outlined,
            busy: _busy == _Report.bookings,
            onTap: () => _export(_Report.bookings),
          ),
          _ReportTile(
            title: 'User growth',
            subtitle: 'CSV - all accounts',
            icon: Icons.download_outlined,
            busy: _busy == _Report.users,
            onTap: () => _export(_Report.users),
          ),
          _ReportTile(
            title: 'Artisan performance',
            subtitle: 'CSV - all time',
            icon: Icons.download_outlined,
            busy: _busy == _Report.artisans,
            onTap: () => _export(_Report.artisans),
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.busy,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title, style: AppTextStyles.titleSmall()),
        subtitle: Text(subtitle),
        trailing: busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.chevron_right),
        onTap: busy ? null : onTap,
      ),
    );
  }
}
