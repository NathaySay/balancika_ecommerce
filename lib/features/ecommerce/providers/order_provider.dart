import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class OrderNotifier extends StateNotifier<List<OrderModel>> {
  OrderNotifier() : super([]);

  OrderModel placeOrder({
    required List<CartItemModel> cartItems,
    required double total,
    String? deliveryAddress,
    String? contactPhone,
    String? orderType,
    String? scheduledFor,
    String? notes,
    String? paymentMethod,
  }) {
    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      items: List.from(cartItems),
      totalAmount: total,
      status: OrderStatus.preparing,
      createdAt: DateTime.now(),
      deliveryAddress: deliveryAddress,
      contactPhone: contactPhone,
      orderType: orderType,
      scheduledFor: scheduledFor,
      notes: notes,
      paymentMethod: paymentMethod,
    );
    state = [order, ...state];
    return order;
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, List<OrderModel>>((ref) {
  return OrderNotifier();
});
