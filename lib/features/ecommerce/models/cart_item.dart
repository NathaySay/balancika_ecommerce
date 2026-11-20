import 'menu_item.dart';

class CartItemModel {
  final MenuItemModel item;
  int quantity;

  CartItemModel({required this.item, this.quantity = 1});

  double get total => item.price * quantity;
}
