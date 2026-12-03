import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

import 'network_image_with_fallback.dart';

/// Add, remove and reorder photos. The first photo is the cover:
/// long-press a photo to make it the cover. Local photos are uploaded to Cloudinary on save.
class PhotoPickerGrid extends StatelessWidget {
  const PhotoPickerGrid({
    super.key,
    required this.items,
    required this.onChanged,
    this.maxPhotos = ImageUtils.maxHousePhotos,
  });

  final List<PhotoItem> items;
  final ValueChanged<List<PhotoItem>> onChanged;
  final int maxPhotos;

  Future<void> _add(BuildContext context) async {
    final remaining = maxPhotos - items.length;
    try {
      final picked = await ImagePickerService().pickMany(limit: remaining);
      if (picked.isEmpty) return;
      onChanged([...items, ...picked.take(remaining).map(PhotoItem.local)]);
    } catch (e) {
      debugPrint('Could not pick photos: $e');
      if (context.mounted) context.showError('Could not open your photos.');
    }
  }

  void _remove(int index) => onChanged([...items]..removeAt(index));

  void _makeCover(int index) {
    if (index == 0) return;
    final next = [...items];
    final item = next.removeAt(index);
    onChanged([item, ...next]);
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = items.length < maxPhotos;
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < items.length; i++)
          _Tile(
            item: items[i],
            isCover: i == 0,
            index: i,
            onRemove: () => _remove(i),
            onLongPress: () => _makeCover(i),
          ),
        if (canAdd) _AddTile(count: items.length, max: maxPhotos, onTap: () => _add(context)),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.item,
    required this.isCover,
    required this.index,
    required this.onRemove,
    required this.onLongPress,
  });

  final PhotoItem item;
  final bool isCover;
  final int index;
  final VoidCallback onRemove;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.isLocal)
              _LocalPhoto(file: item.file!)
            else
              NetworkImageWithFallback(url: item.url),
            if (isCover)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: const Text('Cover', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                ),
              ),
            Positioned(
              top: 2,
              right: 2,
              child: IconButton(
                tooltip: 'Remove photo ${index + 1}',
                onPressed: onRemove,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(backgroundColor: const Color(0x9E000000)),
                icon: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Previews a just-picked photo from its bytes, so it works on web too
/// (`dart:io` File is not available there).
class _LocalPhoto extends StatefulWidget {
  const _LocalPhoto({required this.file});

  final XFile file;

  @override
  State<_LocalPhoto> createState() => _LocalPhotoState();
}

class _LocalPhotoState extends State<_LocalPhoto> {
  late final Future<Uint8List> _bytes = widget.file.readAsBytes();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null) return Image.memory(data, fit: BoxFit.cover);
        if (snapshot.hasError) {
          debugPrint('Could not preview photo: ${snapshot.error}');
          return const ColoredBox(
            color: AppColors.neutralBg,
            child: Icon(Icons.broken_image_outlined, color: AppColors.mute),
          );
        }
        return const ColoredBox(
          color: AppColors.neutralBg,
          child: Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))),
        );
      },
    );
  }
}

class _AddTile extends StatelessWidget {  const _AddTile({required this.count, required this.max, required this.onTap});

  final int count;
  final int max;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_photo_alternate_outlined, color: AppColors.mute),
            const SizedBox(height: 2),
            Text('Add photo', style: AppTextStyles.caption.copyWith(fontSize: 11.5)),
            Text('$count/$max', style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}
