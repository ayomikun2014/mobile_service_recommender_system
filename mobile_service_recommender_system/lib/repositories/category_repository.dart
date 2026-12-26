import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/category_model.dart';
import '../services/demo_data.dart';
import '../services/supabase_service.dart';

class CategoryRepository {
  CategoryRepository({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  List<CategoryModel> _demoCategories = List.from(DemoData.categories);
  final Uuid _uuid = const Uuid();

  Future<void> seedDefaultsIfEmpty() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      if (_demoCategories.isEmpty) {
        _demoCategories = List.from(DemoData.categories);
      }
      return;
    }
    final res = await client.from('categories').select().limit(1);
    if ((res as List).isNotEmpty) return;
    for (final cat in DemoData.categories) {
      await client.from('categories').upsert(cat.toMap());
    }
  }

  Future<List<CategoryModel>> listActive() async {
    await seedDefaultsIfEmpty();
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return _demoCategories.where((c) => c.isActive).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    }
    final res = await client.from('categories').select().eq('is_active', true);
    final list = (res as List)
        .map((d) => CategoryModel.fromMap(d, id: d['id']))
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Every category, including the deactivated ones. The admin screen needs
  /// these so a category does not vanish the moment it is switched off.
  Future<List<CategoryModel>> listAll() async {
    await seedDefaultsIfEmpty();
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return List<CategoryModel>.from(_demoCategories)
        ..sort((a, b) => a.name.compareTo(b.name));
    }
    final res = await client.from('categories').select();
    final list = (res as List)
        .map((d) => CategoryModel.fromMap(d, id: d['id']))
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  Future<CategoryModel> create(CategoryModel category) async {
    final id = category.id.isEmpty ? _uuid.v4() : category.id;
    final model = CategoryModel(
      id: id,
      name: category.name,
      description: category.description,
      iconName: category.iconName,
      isActive: category.isActive,
      createdAt: category.createdAt,
    );
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoCategories.add(model);
      return model;
    }
    await client.from('categories').upsert(model.toMap());
    return model;
  }

  Future<void> update(CategoryModel category) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoCategories.indexWhere((c) => c.id == category.id);
      if (idx >= 0) _demoCategories[idx] = category;
      return;
    }
    await client
        .from('categories')
        .update(category.toMap())
        .eq('id', category.id);
  }

  Future<void> delete(String id) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoCategories.removeWhere((c) => c.id == id);
      return;
    }
    await client.from('categories').delete().eq('id', id);
  }
}
