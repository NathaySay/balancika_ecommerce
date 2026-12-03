import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:my_ecommerces/features/menu/models/category.dart';
import 'package:my_ecommerces/features/menu/models/menu_item.dart';
import 'package:my_ecommerces/features/menu/services/menu_services.dart';

class MenuProvider extends ChangeNotifier {
  final MenuServices _services;

  MenuProvider({MenuServices? services})
    : _services = services ?? MenuServices() {
    Load();
  }

  List<MenuCategory> categories = [];
  List<MenuItem> menuItems = [];
  String selectedCategoryId = 'main';
  bool isLoading = true;
  String? errorMessage;

  Future<void> Load() async {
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
    return categories
        .where((category) => category.id != 'all')
        .map(
          (category) => MapEntry(
            category,
            menuItems.where((item) {
              final itemCategory = item.category.toLowerCase();
              final categoryName = category.name.toLowerCase();
              return item.categoryId == category.id ||
                  itemCategory == category.id.toLowerCase() ||
                  itemCategory == categoryName;
            }).toList(),
          ),
        )
        .where((e) => e.value.isNotEmpty)
        .toList();
  }
}
