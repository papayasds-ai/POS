import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/database_service.dart';

// Categories Provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return await dbService.getAllCategories();
});

// Menu Items Provider
final menuItemsProvider = FutureProvider<List<MenuItem>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return await dbService.getAllMenuItems();
});

// Tables Provider
final tablesProvider = FutureProvider<List<RestaurantTable>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return await dbService.getAllTables();
});

// Settings Provider (already in app_providers.dart but keeping for reference)
// final settingsProvider = FutureProvider<Map<String, String>>((ref) async {
//   final dbService = ref.watch(databaseServiceProvider);
//   return await dbService.getAllSettings();
// });

// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Selected Category Provider
final selectedCategoryProvider = StateProvider<int?>((ref) => null);

// Filtered Menu Items Provider
final filteredMenuItemsProvider = Provider.family<List<MenuItem>, int>((ref, categoryId) {
  final itemsAsync = ref.watch(menuItemsProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return itemsAsync.when(
    data: (items) {
      var filtered = items.where((item) => item.categoryId == categoryId && item.isAvailable).toList();

      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        filtered = filtered.where((item) =>
          item.name.toLowerCase().contains(query) ||
          (item.description?.toLowerCase().contains(query) ?? false)
        ).toList();
      }

      return filtered;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});