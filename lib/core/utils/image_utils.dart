abstract final class ImageUtils {
  /// Picked images are downscaled and compressed by image_picker using these.
  static const double maxDimension = 1280;
  static const int quality = 82;
  static const int maxHousePhotos = 6;
  static const int maxRoomPhotos = 4;
  static const int maxRequestPhotos = 4;
  static const int maxProofPhotos = 1;

  static String contentType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  /// Unique storage file name that keeps the original extension.
  static String uniqueName(String path) {
    final dot = path.lastIndexOf('.');
    final ext = dot == -1 ? 'jpg' : path.substring(dot + 1).toLowerCase();
    return '${DateTime.now().microsecondsSinceEpoch}.$ext';
  }
}
