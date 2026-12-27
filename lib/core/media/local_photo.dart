import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../errors/app_exception.dart';

/// Images are embedded in the local snapshot so picker cache eviction cannot
/// break an avatar or post. A remote adapter can replace this with uploaded IDs.
Future<String?> pickLocalPhoto() async {
  final picker = ImagePicker();
  XFile? file;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final recovered = await picker.retrieveLostData();
    file = recovered.files?.firstOrNull;
    if (recovered.exception != null) {
      throw const AppException(
        'Could not restore the selected photo. Try again.',
      );
    }
  }
  file ??= await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 768,
    maxHeight: 768,
    imageQuality: 75,
    requestFullMetadata: false,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty || bytes.length > 1024 * 1024) {
    throw const AppException('Choose a photo smaller than 1 MB.');
  }
  return 'data:${file.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';
}
