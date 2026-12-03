import 'package:image_picker/image_picker.dart';

/// A photo that is already uploaded ([PhotoItem.network]) or just picked ([PhotoItem.local]).
/// Local photos are uploaded to Cloudinary when the form is saved.
class PhotoItem {
  const PhotoItem.network(String this.url) : file = null;
  const PhotoItem.local(XFile this.file) : url = null;

  final String? url;
  final XFile? file;

  bool get isLocal => file != null;
}
