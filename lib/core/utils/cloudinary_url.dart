/// Adds Cloudinary delivery transformations (auto format, auto quality, max width)
/// to a Cloudinary image URL. Other URLs are returned unchanged.
abstract final class CloudinaryUrl {
  static const _marker = '/image/upload/';

  static String optimized(String url, {int? width}) {
    final i = url.indexOf(_marker);
    if (i == -1 || !url.contains('res.cloudinary.com')) return url;
    final rest = url.substring(i + _marker.length);
    if (rest.startsWith('f_auto') || rest.startsWith('c_limit')) return url; // already transformed
    final transform = [if (width != null) 'c_limit,w_$width', 'f_auto', 'q_auto'].join(',');
    return '${url.substring(0, i + _marker.length)}$transform/$rest';
  }
}
