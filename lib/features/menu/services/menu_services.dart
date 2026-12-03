import 'package:my_ecommerces/features/menu/models/category.dart';
import 'package:my_ecommerces/features/menu/models/menu_item.dart';
import 'package:my_ecommerces/features/menu/services/api_services.dart';

class MenuServices {
  MenuServices({ApiServices? apiServices})
    : _apiServices = apiServices ?? ApiServices();

  final ApiServices _apiServices;

  Future<List<MenuCategory>> fetchCategories() async {
    return const [
      MenuCategory(id: 'all', name: 'All'),
      MenuCategory(id: 'rice', name: 'Rice & Bowls'),
      MenuCategory(id: 'grill', name: 'Grilled'),
      MenuCategory(id: 'noodles', name: 'Noodles'),
      MenuCategory(id: 'soup', name: 'Soups'),
      MenuCategory(id: 'veggie', name: 'Veggies'),
      MenuCategory(id: 'drinks', name: 'Drinks'),
      MenuCategory(id: 'sweets', name: 'Sweets'),
    ];
  }

  Future<List<MenuItem>> fetchMenuItems() => _apiServices.fetchMenuItems();
}
