import 'package:image_picker/image_picker.dart';

import '../utils/image_utils.dart';

/// Picks photos from the gallery or camera, already downscaled and compressed.
class ImagePickerService {
  ImagePickerService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<XFile?> pickOne({ImageSource source = ImageSource.gallery}) => _picker.pickImage(
        source: source,
        maxWidth: ImageUtils.maxDimension,
        maxHeight: ImageUtils.maxDimension,
        imageQuality: ImageUtils.quality,
      );

  /// Picks up to [limit] photos (image_picker requires a limit of at least 2 for multi-pick).
  Future<List<XFile>> pickMany({int limit = ImageUtils.maxHousePhotos}) async {
    if (limit <= 0) return const [];
    if (limit == 1) {
      final one = await pickOne();
      return one == null ? const [] : [one];
    }
    return _picker.pickMultiImage(
      maxWidth: ImageUtils.maxDimension,
      maxHeight: ImageUtils.maxDimension,
      imageQuality: ImageUtils.quality,
      limit: limit,
    );
  }
}
