import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/menu_item.dart';
import '../services/api_services.dart';

final ecommerceApiServicesProvider = Provider<ApiServices>(
  (ref) => ApiServices(),
);

final menuSearchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

final rawMenuItemsProvider = FutureProvider<List<MenuItemModel>>((ref) async {
  final apiServices = ref.watch(ecommerceApiServicesProvider);
  try {
    final apiItems = await apiServices.fetchMenuItems();
    if (apiItems.isNotEmpty) {
      return apiItems;
    }
    return fallbackMenuItems;
  } catch (_) {
    return fallbackMenuItems;
  }
});

bool _matchCategory(String itemCategory, String selectedCategory) {
  if (selectedCategory == 'All') return true;
  final itemCat = itemCategory.trim().toLowerCase();
  final selCat = selectedCategory.trim().toLowerCase();
  if (itemCat == selCat) return true;

  if (selCat.contains('rice') && itemCat.contains('rice')) return true;
  if (selCat.contains('grill') && itemCat.contains('grill')) return true;
  if (selCat.contains('noodle') && itemCat.contains('noodle')) return true;
  if (selCat.contains('soup') && itemCat.contains('soup')) return true;
  if (selCat.contains('veggie') &&
      (itemCat.contains('veggie') || itemCat.contains('vegetable'))) {
    return true;
  }
  if (selCat.contains('drink') && itemCat.contains('drink')) return true;
  if (selCat.contains('sweet') &&
      (itemCat.contains('sweet') || itemCat.contains('dessert'))) {
    return true;
  }

  return itemCat.contains(selCat) || selCat.contains(itemCat);
}

final filteredMenuItemsProvider =
    Provider<AsyncValue<List<MenuItemModel>>>((ref) {
      final menuItemsAsync = ref.watch(rawMenuItemsProvider);
      final category = ref.watch(selectedCategoryProvider);
      final query = ref.watch(menuSearchQueryProvider).toLowerCase();

      return menuItemsAsync.whenData((items) {
        return items.where((item) {
          final matchesCategory = _matchCategory(item.category, category);
          final matchesQuery = item.name.toLowerCase().contains(query);
          return matchesCategory && matchesQuery;
        }).toList();
      });
    });

const fallbackMenuItems = [
  MenuItemModel(
    id: 'fish-amok',
    name: 'Amok Trey',
    category: 'Soups',
    description:
        'Steamed fish curry in coconut milk with kroeung (lemongrass, turmeric and galangal paste), gently cooked in banana leaves and crowned with silky coconut cream.',
    price: 2.75,
    imageUrl: 'assets/images/fish-amok.jpg',
    tag: 'National dish',
    rating: 4.9,
  ),
  MenuItemModel(
    id: 'beef-lok-lak',
    name: 'Beef Lok Lak',
    category: 'Grilled',
    description:
        'Wok-seared beef cubes marinated in oyster sauce and Kampot pepper, served with fresh lettuce, tomato, cucumber and a lime–salt–pepper dipping sauce.',
    price: 5.00,
    imageUrl: 'assets/images/beef-lok-lak.jpg',
    tag: 'Bestseller',
    rating: 4.8,
  ),
  MenuItemModel(
    id: 'bai-sach-chrouk',
    name: 'Bai Sach Chrouk',
    category: 'Rice & Bowls',
    description:
        'Thinly sliced pork marinated in garlic and coconut milk, grilled over charcoal and served over broken rice with pickled vegetables and a bowl of clear broth.',
    price: 2.25,
    imageUrl: 'assets/images/bai-sach-chrouk.jpg',
    tag: 'Breakfast classic',
    rating: 4.9,
  ),
  MenuItemModel(
    id: 'kuy-teav',
    name: 'Kuy Teav',
    category: 'Noodles',
    description:
        'Clear rice-noodle soup with slow-simmered pork bone broth, sliced pork, shrimp and beef balls, topped with fried garlic, bean sprouts and fresh herbs.',
    price: 3.00,
    imageUrl: 'assets/images/kuy-teav.jpg',
    tag: 'Fan favorite',
    rating: 4.7,
  ),
  MenuItemModel(
    id: 'num-banh-chok',
    name: 'Num Banh Chok',
    category: 'Noodles',
    description:
        'Fresh rice noodles topped with a fragrant fish curry gravy, crisp banana blossom, cucumber, long beans and a bouquet of edible flowers and herbs.',
    price: 1.50,
    imageUrl: 'assets/images/num-banh-chok.jpg',
    tag: "Grandma's recipe",
    rating: 4.8,
  ),
  MenuItemModel(
    id: 'cha-kroeung-sach-moan',
    name: 'Sach Moan Cha Kroeung',
    category: 'Grilled',
    description:
        'Sliced chicken stir-fried with lemongrass–kroeung paste, bell peppers and fresh basil — bold, aromatic and made for sharing.',
    price: 2.50,
    imageUrl: 'assets/images/sach-moan-cha-kroeung.jpg',
    rating: 4.7,
  ),
  MenuItemModel(
    id: 'somlar-kako',
    name: 'Somlar Kako',
    category: 'Veggies',
    description:
        'A traditional sweet-and-sour soup with young tamarind leaves, pumpkin, yardlong beans and glutinous rice dumplings in a savory fish broth.',
    price: 2.25,
    imageUrl: 'assets/images/somlar-kako.jpg',
    tag: 'Traditional',
    rating: 4.6,
  ),
  MenuItemModel(
    id: 'coffee-milk',
    name: 'Cafe Dosko',
    category: 'Drinks',
    description:
        'Slow-dripped Cambodian iced coffee, brewed dark and strong, poured over condensed milk and ice — sweet, bold and made by the glass.',
    price: 1.50,
    imageUrl: 'assets/images/kafe-dobob.jpg',
    tag: 'Refreshing',
    rating: 4.9,
  ),
  MenuItemModel(
    id: 'tek-kompi',
    name: 'Tek Kompi',
    category: 'Drinks',
    description:
        'Chilled iced tea with a squeeze of lime — light, crisp and the perfect partner to anything spicy on the menu.',
    price: 1.00,
    imageUrl: 'assets/images/tek-kompi.jpg',
    tag: 'New',
    rating: 4.8,
  ),
  MenuItemModel(
    id: 'sdao-siem-reap',
    name: 'Pisang Avey',
    category: 'Sweets',
    description:
        'Crispy fried banana fritters drizzled with palm sugar caramel and topped with a scoop of vanilla ice cream.',
    price: 2.00,
    imageUrl: 'assets/images/pisang-avey.jpg',
    tag: 'Sweet',
    rating: 4.8,
  ),
];
