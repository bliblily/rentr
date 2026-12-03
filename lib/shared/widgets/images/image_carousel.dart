import 'package:flutter/material.dart';

import 'network_image_with_fallback.dart';

/// Swipeable images with a dot indicator at the bottom center.
/// Fills its parent, or pass [height].
class ImageCarousel extends StatefulWidget {
  const ImageCarousel({
    super.key,
    required this.urls,
    this.height,
    this.showDots = true,
    this.dotsBottom = 10,
    this.onPageChanged,
  });

  final List<String> urls;
  final double? height;
  final bool showDots;
  final double dotsBottom;
  final ValueChanged<int>? onPageChanged;

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void didUpdateWidget(ImageCarousel old) {
    super.didUpdateWidget(old);
    if (_index >= widget.urls.length && widget.urls.isNotEmpty) {
      _index = widget.urls.length - 1;
      if (_controller.hasClients) _controller.jumpToPage(_index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    final content = Semantics(
      label: urls.isEmpty ? 'No photos' : 'Photo ${_index + 1} of ${urls.length}',
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (urls.isEmpty)
            const NetworkImageWithFallback(url: null)
          else
            PageView.builder(
              controller: _controller,
              itemCount: urls.length,
              onPageChanged: (i) {
                setState(() => _index = i);
                widget.onPageChanged?.call(i);
              },
              itemBuilder: (_, i) => NetworkImageWithFallback(url: urls[i]),
            ),
          if (widget.showDots && urls.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: widget.dotsBottom,
              child: IgnorePointer(child: _Dots(count: urls.length, index: _index)),
            ),
        ],
      ),
    );
    return widget.height == null ? content : SizedBox(height: widget.height, child: content);
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? Colors.white : const Color(0x8CFFFFFF),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
