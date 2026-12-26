import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_recommender_system/models/category_model.dart';
import 'package:mobile_service_recommender_system/providers/category_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/widgets/error_view.dart';

/// Manages the shared `categories` table. Anything changed here changes the
/// trades clients can browse in both apps.
class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final description = TextEditingController();

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: name,
                label: 'Name',
                onChanged: (_) => setDialogState(() {}),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: description,
                label: 'Description',
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: name.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (save != true) return;

    try {
      await ref
          .read(categoryRepositoryProvider)
          .create(
            CategoryModel(
              // The shared table keys categories by slug, which is what the
              // bookings and artisan rows store in `category_id`.
              id: name.text.trim().toLowerCase().replaceAll(
                RegExp(r'[^a-z0-9]+'),
                '_',
              ),
              name: name.text.trim(),
              description: description.text.trim(),
              createdAt: DateTime.now(),
            ),
          );
      ref.invalidate(allCategoriesProvider);
      ref.invalidate(categoriesProvider);
      if (context.mounted) _snack(context, 'Category added');
    } catch (e) {
      if (context.mounted) {
        _snack(context, 'Could not add: ${AppError.message(e)}');
      }
    }
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
    bool active,
  ) async {
    try {
      await ref
          .read(categoryRepositoryProvider)
          .update(
            CategoryModel(
              id: category.id,
              name: category.name,
              description: category.description,
              iconName: category.iconName,
              isActive: active,
              createdAt: category.createdAt,
            ),
          );
      ref.invalidate(allCategoriesProvider);
      ref.invalidate(categoriesProvider);
      if (context.mounted) {
        _snack(
          context,
          active ? '${category.name} is live' : '${category.name} hidden',
        );
      }
    } catch (e) {
      if (context.mounted) {
        _snack(context, 'Could not update: ${AppError.message(e)}');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _add(context, ref),
          ),
        ],
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView.from(
          e,
          onRetry: () => ref.invalidate(allCategoriesProvider),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(allCategoriesProvider),
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.category)),
                title: Text(c.name, style: AppTextStyles.titleSmall()),
                subtitle: Text(c.description),
                trailing: Switch(
                  value: c.isActive,
                  onChanged: (v) => _toggle(context, ref, c, v),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
