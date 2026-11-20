import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class OrderNotifier extends StateNotifier<List<OrderModel>> {
  OrderNotifier() : super([]);

  OrderModel placeOrder(List<CartItemModel> cartItems, double total) {
    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      items: List.from(cartItems),
      totalAmount: total,
      status: OrderStatus.preparing,
      createdAt: DateTime.now(),
    );
    state = [order, ...state];
    return order;
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, List<OrderModel>>((ref) {
  return OrderNotifier();
});
