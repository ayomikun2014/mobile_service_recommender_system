import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';

/// A horizontal strip of square thumbnails. Tapping one opens the full-screen
/// viewer at that image, where the rest can be swiped through.
class ImageThumbRow extends StatelessWidget {
  const ImageThumbRow({
    super.key,
    required this.urls,
    this.size = 100,
    this.heroPrefix = 'img',
  });

  final List<String> urls;
  final double size;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => FullScreenImageViewer.open(
            context,
            urls: urls,
            initialIndex: i,
            heroPrefix: heroPrefix,
          ),
          child: Hero(
            tag: '$heroPrefix-$i',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                urls[i],
                width: size,
                height: size,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : Container(
                        width: size,
                        height: size,
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        child: const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                errorBuilder: (_, __, ___) => Container(
                  width: size,
                  height: size,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.broken_image_outlined, size: 20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen, pinch-to-zoom viewer. Swipe left/right for the other images.
class FullScreenImageViewer extends StatefulWidget {
  const FullScreenImageViewer({
    super.key,
    required this.urls,
    this.initialIndex = 0,
    this.heroPrefix = 'img',
  });

  final List<String> urls;
  final int initialIndex;
  final String heroPrefix;

  static Future<void> open(
    BuildContext context, {
    required List<String> urls,
    int initialIndex = 0,
    String heroPrefix = 'img',
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FullScreenImageViewer(
          urls: urls,
          initialIndex: initialIndex,
          heroPrefix: heroPrefix,
        ),
      ),
    );
  }

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: widget.urls.length > 1
            ? Text(
                '${_index + 1} of ${widget.urls.length}',
                style: const TextStyle(fontSize: 15),
              )
            : null,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.urls.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => Center(
          child: Hero(
            tag: '${widget.heroPrefix}-$i',
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Image.network(
                widget.urls[i],
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog that lays every image out in a scrollable row. Tapping one opens it
/// full screen, so the viewer can then step through them one by one.
class ImageGalleryDialog extends StatelessWidget {
  const ImageGalleryDialog({
    super.key,
    required this.urls,
    this.title,
    this.subtitle,
    this.heroPrefix = 'gallery',
  });

  final List<String> urls;
  final String? title;
  final String? subtitle;
  final String heroPrefix;

  static Future<void> open(
    BuildContext context, {
    required List<String> urls,
    String? title,
    String? subtitle,
    String heroPrefix = 'gallery',
  }) {
    if (urls.isEmpty) return Future.value();
    return showDialog(
      context: context,
      builder: (_) => ImageGalleryDialog(
        urls: urls,
        title: title,
        subtitle: subtitle,
        heroPrefix: heroPrefix,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? 'Photos',
                        style: AppTextStyles.titleMedium(),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(subtitle!, style: AppTextStyles.caption()),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${urls.length} ${urls.length == 1 ? 'photo' : 'photos'} · tap to view',
              style: AppTextStyles.caption(),
            ),
            const SizedBox(height: 14),
            ImageThumbRow(urls: urls, size: 120, heroPrefix: heroPrefix),
          ],
        ),
      ),
    );
  }
}
