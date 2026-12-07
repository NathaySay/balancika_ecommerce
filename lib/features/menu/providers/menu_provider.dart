import 'package:flutter/foundation.dart';
import 'package:my_ecommerces/features/menu/models/category.dart';
import 'package:my_ecommerces/features/menu/models/menu_item.dart';
import 'package:my_ecommerces/features/menu/services/menu_services.dart';

class MenuProvider extends ChangeNotifier {
  final MenuServices _services;

  MenuProvider({MenuServices? services})
    : _services = services ?? MenuServices() {
    load();
  }

  List<MenuCategory> categories = [];
  List<MenuItem> menuItems = [];
  String selectedCategoryId = 'all';
  bool isLoading = true;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      categories = await _services.fetchCategories();
      menuItems = await _services.fetchMenuItems();
    } catch (error) {
      errorMessage = error.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  void selectCategory(String categoryId) {
    selectedCategoryId = categoryId;
    notifyListeners();
  }

  List<MapEntry<MenuCategory, List<MenuItem>>> get groupedItems {
    final targetCategories = selectedCategoryId == 'all'
        ? categories.where((category) => category.id != 'all')
        : categories.where((category) => category.id == selectedCategoryId);

    return targetCategories
        .map(
          (category) => MapEntry(
            category,
            menuItems
                .where((item) => _itemMatchesCategory(item, category))
                .toList(),
          ),
        )
        .where((e) => e.value.isNotEmpty)
        .toList();
  }

  bool _itemMatchesCategory(MenuItem item, MenuCategory category) {
    if (item.categoryId != null &&
        item.categoryId!.toLowerCase() == category.id.toLowerCase()) {
      return true;
    }
    final itemCategory = item.category.toLowerCase().trim();
    final categoryId = category.id.toLowerCase().trim();
    final categoryName = category.name.toLowerCase().trim();

    if (itemCategory.isEmpty) return false;

    return itemCategory == categoryId ||
        itemCategory == categoryName ||
        itemCategory.contains(categoryId) ||
        categoryName.contains(itemCategory) ||
        categoryId.contains(itemCategory);
  }
}
