import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_service_recommender_system/models/portfolio_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/image_gallery.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

/// Work samples the artisan posts. Items land on the shared `portfolio`
/// table, so anything added here also shows in ArtisanHub.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  final _picker = ImagePicker();
  List<PortfolioModel> _items = const [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final items = await ref
          .read(portfolioRepositoryProvider)
          .listForArtisan(me.uid);
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) _snack('Could not load portfolio: ${_clean(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  String _clean(Object e) => AppError.message(e);

  Future<void> _addItem() async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) return;

    final titleController = TextEditingController();
    final descController = TextEditingController();
    // One item can carry several photos, and at least one is required.
    final images = <File>[];

    final add = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final canSave =
              images.isNotEmpty && titleController.text.trim().isNotEmpty;

          Future<void> pick() async {
            final picked = await _picker.pickMultiImage(imageQuality: 80);
            if (picked.isEmpty) return;
            setDialogState(
              () => images.addAll(picked.map((x) => File(x.path))),
            );
          }

          return AlertDialog(
            title: const Text('Add portfolio item'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (images.isNotEmpty) ...[
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: images.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                images[i],
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: IconButton.filledTonal(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    setDialogState(() => images.removeAt(i)),
                                icon: const Icon(Icons.close, size: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${images.length} selected',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: pick,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      images.isEmpty
                          ? 'Add photos (required)'
                          : 'Add more photos',
                    ),
                  ),
                  if (images.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'At least one photo is required.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: titleController,
                    label: 'Title',
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: descController,
                    label: 'Description',
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: canSave ? () => Navigator.pop(ctx, true) : null,
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );

    if (add != true || !mounted) return;

    setState(() => _saving = true);
    try {
      final storage = ref.read(storageServiceProvider);
      final urls = <String>[];
      for (final file in images) {
        urls.add(
          await storage.uploadBusinessImage(artisanId: me.uid, file: file),
        );
      }

      await ref
          .read(portfolioRepositoryProvider)
          .add(
            artisanId: me.uid,
            title: titleController.text.trim(),
            description: descController.text.trim(),
            imageUrls: urls,
          );

      await _load();
      if (mounted) _snack('Portfolio item added');
    } catch (e) {
      if (mounted) _snack('Could not add item: ${_clean(e)}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete(PortfolioModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item'),
        content: Text('Remove ${item.title} from your portfolio?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref
          .read(portfolioRepositoryProvider)
          .delete(item.id, item.artisanId);
      await _load();
      if (mounted) _snack('Item removed');
    } catch (e) {
      if (mounted) _snack('Could not delete: ${_clean(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : _addItem,
        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: const Text('Add work'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? const EmptyState(
              title: 'No work posted yet',
              message:
                  'Add photos of jobs you have completed so clients can see your work.',
              icon: Icons.photo_library_outlined,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: _items.length,
                itemBuilder: (_, i) => _PortfolioTile(
                  item: _items[i],
                  onDelete: () => _delete(_items[i]),
                ),
              ),
            ),
    );
  }
}

/// One item. Several photos collapse into a single tile with a count badge —
/// tapping it opens the row of thumbnails, and tapping one of those opens the
/// photos full screen one by one.
class _PortfolioTile extends StatelessWidget {
  const _PortfolioTile({required this.item, required this.onDelete});

  final PortfolioModel item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final images = item.allImages;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => ImageGalleryDialog.open(
        context,
        urls: images,
        title: item.title,
        subtitle: item.description.isEmpty ? null : item.description,
        heroPrefix: 'portfolio-${item.id}',
      ),
      onLongPress: onDelete,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: images.isEmpty
                      ? Container(color: scheme.surfaceContainerHighest)
                      : Image.network(
                          images.first,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: scheme.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                ),
                if (item.hasMultipleImages)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.collections,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleSmall(),
          ),
          if (item.description.isNotEmpty)
            Text(
              item.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall(color: scheme.outline),
            ),
        ],
      ),
    );
  }
}
