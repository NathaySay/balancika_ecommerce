import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartNotifier extends StateNotifier<List<CartItemModel>> {
  CartNotifier() : super([]);

  void addItem(MenuItemModel item) {
    final index = state.indexWhere((ci) => ci.item.id == item.id);
    if (index >= 0) {
      state[index].quantity++;
      state = [...state];
    } else {
      state = [...state, CartItemModel(item: item)];
    }
  }

  void removeItem(MenuItemModel item) {
    final index = state.indexWhere((ci) => ci.item.id == item.id);
    if (index >= 0) {
      if (state[index].quantity > 1) {
        state[index].quantity--;
        state = [...state];
      } else {
        state = state.where((ci) => ci.item.id != item.id).toList();
      }
    }
  }

  void clear() {
    state = [];
  }

  int get totalCount => state.fold(0, (sum, ci) => sum + ci.quantity);
  double get totalPrice => state.fold(0.0, (sum, ci) => sum + ci.total);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  return CartNotifier();
});
