import 'dart:convert';

import 'package:flutter/services.dart';

/// Cloudinary settings.
///
/// Preferred: pass them at build time so no config file is bundled:
///   flutter run --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud --dart-define=CLOUDINARY_UPLOAD_PRESET=your_preset
/// or keep them in env.json and use --dart-define-from-file=env.json.
///
/// Fallback: when the build-time defines are missing (e.g. an IDE run
/// configuration without the flag), the same keys are read from the bundled
/// env.json asset, so running the app still works.
///
/// The upload preset must be *unsigned*. In the Cloudinary console restrict it
/// (allowed formats, max file size) because anyone who knows the preset name
/// can upload with it. The API secret never goes in the app.
abstract final class CloudinaryConfig {
  static const _envCloudName = String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const _envUploadPreset = String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');

  static String _cloudName = _envCloudName;
  static String _uploadPreset = _envUploadPreset;

  static String get cloudName => _cloudName;
  static String get uploadPreset => _uploadPreset;

  static bool get isConfigured => _cloudName.isNotEmpty && _uploadPreset.isNotEmpty;

  /// Loads env.json when the build-time defines were not provided.
  static Future<void> load() async {
    if (isConfigured) return;
    try {
      final raw = await rootBundle.loadString('env.json');
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _cloudName = (map['CLOUDINARY_CLOUD_NAME'] as String? ?? '').trim();
      _uploadPreset = (map['CLOUDINARY_UPLOAD_PRESET'] as String? ?? '').trim();
    } catch (_) {
      // Missing or invalid asset: stay unconfigured and show the friendly error.
    }
  }

  static Uri get uploadUri => Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');
}
