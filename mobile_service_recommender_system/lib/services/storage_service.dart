import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'supabase_service.dart';

class StorageService {
  StorageService({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final Uuid _uuid = const Uuid();

  // Bucket names are shared with the companion ArtisanHub app so that images
  // uploaded from either app land in the same place and resolve for both.
  static const String profileBucket = 'profile_images';
  static const String portfolioBucket = 'portfolio';
  static const String bookingBucket = 'booking_images';
  static const String chatBucket = 'chat_images';

  Future<String> uploadProfileImage({
    required String userId,
    required File file,
  }) => _upload(
    bucket: profileBucket,
    path: '$userId/${_uuid.v4()}.jpg',
    file: file,
  );

  Future<String> uploadBusinessImage({
    required String artisanId,
    required File file,
  }) => _upload(
    bucket: portfolioBucket,
    path: '$artisanId/${_uuid.v4()}.jpg',
    file: file,
  );

  Future<String> uploadChatImage({
    required String chatId,
    required File file,
  }) => _upload(
    bucket: chatBucket,
    path: '$chatId/${_uuid.v4()}.jpg',
    file: file,
  );

  Future<String> uploadBookingImage({
    required String bookingId,
    required File file,
  }) => _upload(
    bucket: bookingBucket,
    path: '$bookingId/${_uuid.v4()}.jpg',
    file: file,
  );

  Future<String> _upload({
    required String bucket,
    required String path,
    required File file,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return 'demo://storage/$bucket/$path';
    }

    await client.storage
        .from(bucket)
        .upload(
          path,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );

    return client.storage.from(bucket).getPublicUrl(path);
  }

  Future<void> deleteByUrl(String downloadUrl) async {
    final client = _client;
    if (SupabaseService.isDemoMode ||
        downloadUrl.startsWith('demo://') ||
        client == null) {
      return;
    }

    try {
      final uri = Uri.parse(downloadUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.length >= 2) {
        final bucket = pathSegments[pathSegments.length - 2];
        final filePath = pathSegments.last;
        await client.storage.from(bucket).remove([filePath]);
      }
    } catch (e, st) {
      debugPrint('Storage delete failed: $e\n$st');
    }
  }
}
