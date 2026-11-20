import 'package:my_ecommerces/features/menu/models/category.dart';
import 'package:my_ecommerces/features/menu/models/menu_item.dart';

class MenuServices {
  Future<List<MenuCategory>> fetchCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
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

  Future<List<MenuItem>> fetchMenuItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      MenuItem(
        id: 'fish-amok',
        name: 'Amok Trey',
        khmerName: 'អាម៉ុកត្រី',
        subtitle: 'Steamed Fish Curry',
        imageUrl: 'assets/images/fish-amok.jpg',
        priceUsd: 8.75,
        priceKhr: 35000,
        categoryId: 'soup',
      ),
      MenuItem(
        id: 'beef-lok-lak',
        name: 'Beef Lok Lak',
        khmerName: 'ឡុកឡាក់សាច់គោ',
        subtitle: 'Wok-seared Beef',
        imageUrl: 'assets/images/beef-lok-lak.jpg',
        priceUsd: 10.00,
        priceKhr: 40000,
        categoryId: 'grill',
      ),
      MenuItem(
        id: 'bai-sach-chrouk',
        name: 'Bai Sach Chrouk',
        khmerName: 'បាយសាច់ជ្រូក',
        subtitle: 'Grilled Pork & Rice',
        imageUrl: 'assets/images/bai-sach-chrouk.jpg',
        priceUsd: 6.25,
        priceKhr: 25000,
        categoryId: 'rice',
      ),
      MenuItem(
        id: 'kuy-teav',
        name: 'Kuy Teav',
        khmerName: 'គុយទាវ',
        subtitle: 'Pork Noodle Soup',
        imageUrl: 'assets/images/kuy-teav.jpg',
        priceUsd: 5.00,
        priceKhr: 20000,
        categoryId: 'noodles',
      ),
      MenuItem(
        id: 'num-banh-chok',
        name: 'Num Banh Chok',
        khmerName: 'នំបញ្ចុក',
        subtitle: 'Khmer Rice Noodles',
        imageUrl: 'assets/images/num-banh-chok.jpg',
        priceUsd: 5.50,
        priceKhr: 22000,
        categoryId: 'noodles',
      ),
      MenuItem(
        id: 'cha-kroeung-sach-moan',
        name: 'Sach Moan Cha Kroeung',
        khmerName: 'សាច់មាន់ឆាគ្រឿង',
        subtitle: 'Lemongrass Chicken',
        imageUrl: 'assets/images/sach-moan-cha-kroeung.jpg',
        priceUsd: 7.50,
        priceKhr: 30000,
        categoryId: 'grill',
      ),
      MenuItem(
        id: 'somlar-kako',
        name: 'Somlar Kako',
        khmerName: 'សម្លកកោ',
        subtitle: 'Traditional Khmer Soup',
        imageUrl: 'assets/images/somlar-kako.jpg',
        priceUsd: 6.25,
        priceKhr: 25000,
        categoryId: 'veggie',
      ),
      MenuItem(
        id: 'coffee-milk',
        name: 'Kafe Dodob',
        khmerName: 'កាហ្វេទឹកដោះគោ',
        subtitle: 'Iced Coffee',
        imageUrl: 'assets/images/kafe-dobob.jpg',
        priceUsd: 1.00,
        priceKhr: 4000,
        categoryId: 'drinks',
      ),
      MenuItem(
        id: 'tek-kompi',
        name: 'Tek Kompi',
        khmerName: 'ទឹកកំប៉ុង',
        subtitle: 'Iced Tea with Lime',
        imageUrl: 'assets/images/tek-kompi.jpg',
        priceUsd: 2.00,
        priceKhr: 8000,
        categoryId: 'drinks',
      ),
      MenuItem(
        id: 'sdao-siem-reap',
        name: 'Pisang Avey',
        khmerName: 'ចេកបំពង',
        subtitle: 'Fried Banana Fritters',
        imageUrl: 'assets/images/pisang-avey.jpg',
        priceUsd: 3.00,
        priceKhr: 12000,
        categoryId: 'sweets',
      ),
    ];
  }
}
