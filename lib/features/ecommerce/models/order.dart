import 'cart_item.dart';

enum OrderStatus { pending, preparing, delivered, cancelled }

class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final String? deliveryAddress;
  final String? contactPhone;
  final String? orderType;
  final String? scheduledFor;
  final String? notes;
  final String? paymentMethod;

  OrderModel({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.deliveryAddress,
    this.contactPhone,
    this.orderType,
    this.scheduledFor,
    this.notes,
    this.paymentMethod,
  });
}
