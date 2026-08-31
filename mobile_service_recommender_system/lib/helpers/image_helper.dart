import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Image selection helpers using [ImagePicker].
abstract final class ImageHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickFromGallery({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    try {
      return _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality ?? 85,
      );
    } catch (e, st) {
      debugPrint('ImageHelper.pickFromGallery: $e\n$st');
      return null;
    }
  }

  static Future<XFile?> pickFromCamera({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    try {
      return _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality ?? 85,
      );
    } catch (e, st) {
      debugPrint('ImageHelper.pickFromCamera: $e\n$st');
      return null;
    }
  }

  static Future<List<XFile>> pickMultipleFromGallery({
    int? limit,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    try {
      return _picker.pickMultiImage(
        limit: limit,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality ?? 85,
      );
    } catch (e, st) {
      debugPrint('ImageHelper.pickMultipleFromGallery: $e\n$st');
      return [];
    }
  }

  static Future<File?> pickFileFromGallery({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    final xFile = await pickFromGallery(
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
    );
    if (xFile == null) return null;
    return File(xFile.path);
  }

  static Future<File?> pickFileFromCamera({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    final xFile = await pickFromCamera(
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
    );
    if (xFile == null) return null;
    return File(xFile.path);
  }
}
