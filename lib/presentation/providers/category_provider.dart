import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/hive_service.dart';
import '../../data/models/category_model.dart';
import '../../core/design/brut_theme.dart';

final categoryProvider = StateNotifierProvider<CategoryNotifier, List<CategoryModel>>((ref) {
  return CategoryNotifier();
});

class CategoryNotifier extends StateNotifier<List<CategoryModel>> {
  CategoryNotifier() : super([]) {
    _init();
  }

  void _init() {
    final box = HiveService.categoriesBox;
    if (box.isEmpty) {
      // Seed initial categories
      final initial = [
        CategoryModel.create(name: 'PERSONAL', colorValue: BrutColors.kHoneysuckle.toARGB32()),
        CategoryModel.create(name: 'WORK', colorValue: BrutColors.kCoralBlush.toARGB32()),
        CategoryModel.create(name: 'HEALTH', colorValue: BrutColors.kSage.toARGB32()),
        CategoryModel.create(name: 'STUDY', colorValue: BrutColors.kFuzzyPeach.toARGB32()),
        CategoryModel.create(name: 'FINANCE', colorValue: BrutColors.kMossGreen.toARGB32()),
      ];
      box.addAll(initial);
    }
    state = box.values.toList();
  }

  Future<void> addCategory(String name, int colorValue) async {
    final category = CategoryModel.create(
      name: name.toUpperCase(),
      colorValue: colorValue,
    );
    await HiveService.categoriesBox.add(category);
    state = [...state, category];
  }

  Future<void> deleteCategory(String id) async {
    final box = HiveService.categoriesBox;
    final index = state.indexWhere((c) => c.id == id);
    if (index != -1) {
      final category = state[index];
      // Use the HiveObject's own key for reliable deletion,
      // not a list index (which may not match Hive's internal key index).
      await box.delete(category.key);
      state = state.where((c) => c.id != id).toList();
    }
  }
}
