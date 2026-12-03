import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';

final imagePickerServiceProvider = Provider<ImagePickerService>((ref) => ImagePickerService());

final cloudinaryServiceProvider = Provider<CloudinaryService>((ref) {
  final service = CloudinaryService();
  ref.onDispose(service.dispose);
  return service;
});
