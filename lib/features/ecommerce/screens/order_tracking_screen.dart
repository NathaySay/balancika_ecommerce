import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_ecommerces/features/ecommerce/screens/menu_screen.dart';

import '../providers/order_provider.dart';

class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  static const _accent = Color(0xFF55745B);
  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () =>
          orders.isNotEmpty ? orders.first : throw Exception('Order not found'),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      appBar: AppBar(
        title: const Text('Order Status'),
        backgroundColor: const Color(0xFFF7F7F2),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 72, color: _accent),
            const SizedBox(height: 12),
            Text(
              'Order Placed Successfully!',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold, color: _ink),
            ),
            const SizedBox(height: 4),
            Text(
              'Order ID: ${order.id}',
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 24),

            // Delivery Location Info Box
            if (order.deliveryAddress != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on, color: _accent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Delivery Location',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.deliveryAddress!,
                      style: const TextStyle(fontSize: 13, color: _ink),
                    ),
                    if (order.contactPhone != null &&
                        order.contactPhone!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Contact: ${order.contactPhone}',
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: 14),

            // Order Details Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _ink,
                    ),
                  ),
                  const Divider(height: 20),
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.quantity} × ${item.item.name}'),
                          Text('\$${item.total.toStringAsFixed(2)}'),
                        ],
                      ),
                    ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Paid',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${order.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _accent,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MenuScreenEcommerce(),
                  ),
                ),
                child: const Text(
                  'Back to Menu',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
