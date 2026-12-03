import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/cloudinary_config.dart';
import '../errors/app_exception.dart';
import '../utils/photo_item.dart';

/// Uploads photos to Cloudinary (unsigned preset) and returns their https URLs.
/// Deleting images needs the API secret, so it must be done from a Cloud Function,
/// not from the app.
class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String> uploadImage(XFile file, {required String folder}) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const AppException(
        'Photo uploads are not set up yet. Put your Cloudinary cloud name and '
        'unsigned preset in env.json, then restart the app.',
      );
    }
    try {
      final bytes = await file.readAsBytes();
      final request = http.MultipartRequest('POST', CloudinaryConfig.uploadUri)
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..fields['folder'] = folder
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));

      final response = await _client.send(request).timeout(const Duration(seconds: 60));
      final body = await response.stream.bytesToString();
      if (response.statusCode != 200) {
        throw AppException(_errorMessage(body) ?? 'Photo upload failed. Please try again.');
      }
      final url = (jsonDecode(body) as Map<String, dynamic>)['secure_url'] as String?;
      if (url == null) throw const AppException('Photo upload failed. Please try again.');
      return url;
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const AppException('Upload timed out. Check your connection and try again.');
    } on Exception {
      throw const AppException('Photo upload failed. Check your connection and try again.');
    }
  }

  /// Uploads only the local photos (in parallel) and returns every photo's URL in the
  /// original order, ready to store in Firestore.
  Future<List<String>> resolvePhotos(List<PhotoItem> items, {required String folder}) async {
    final uploads = <int, Future<String>>{
      for (var i = 0; i < items.length; i++)
        if (items[i].isLocal) i: uploadImage(items[i].file!, folder: folder),
    };
    final uploaded = <int, String>{};
    await Future.wait(uploads.entries.map((e) async => uploaded[e.key] = await e.value));
    return [
      for (var i = 0; i < items.length; i++) items[i].isLocal ? uploaded[i]! : items[i].url!,
    ];
  }

  void dispose() => _client.close();

  static String? _errorMessage(String body) {
    try {
      final error = (jsonDecode(body) as Map<String, dynamic>)['error'];
      return error is Map ? error['message'] as String? : null;
    } catch (_) {
      return null;
    }
  }
}
