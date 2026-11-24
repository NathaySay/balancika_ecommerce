import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';
import '../providers/order_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/location_picker_sheet.dart';
import 'order_tracking_screen.dart';

enum OrderType {
  delivery('Delivery', Icons.delivery_dining_outlined),
  pickup('Pickup', Icons.shopping_bag_outlined),
  dineIn('Dine-in', Icons.table_restaurant_outlined);

  const OrderType(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PaymentMethod {
  card('Card', Icons.credit_card_outlined),
  cash('Cash', Icons.payments_outlined),
  wallet('Wallet', Icons.account_balance_wallet_outlined);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

class CheckoutLine {
  final String name;
  final double unitPrice;
  final int quantity;

  const CheckoutLine({
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  double get total => unitPrice * quantity;
}

class CheckoutScreen extends ConsumerStatefulWidget {
  final List<CheckoutLine> lines;

  const CheckoutScreen({super.key, required this.lines});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);
  static const _accent = Color(0xFF55745B);
  static const _background = Color(0xFFF7F7F2);
  static const _deliveryFee = 3.00;

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController(text: '012 345 6789');
  final _notesController = TextEditingController();

  OrderType _orderType = OrderType.delivery;
  bool _asap = true;
  TimeOfDay? _scheduledTime;
  PaymentMethod _payment = PaymentMethod.cash;

  bool get _isDelivery => _orderType == OrderType.delivery;
  double get _subtotal => widget.lines.fold(0.0, (sum, l) => sum + l.total);
  double get _deliveryCharge => _isDelivery ? _deliveryFee : 0;
  double get _total => _subtotal + _deliveryCharge;

  @override
  void dispose() {
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _scheduledTime = picked);
    }
  }

  Future<void> _openLocationPicker({AddressModel? editAddress}) async {
    final result = await LocationPickerSheet.show(
      context,
      initialAddress: editAddress,
    );
    if (result != null) {
      ref.read(selectedAddressIdProvider.notifier).state = result.id;
    }
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;

    if (!_asap && _scheduledTime == null) {
      _showMessage('Please choose a time for your order.');
      return;
    }

    final selectedAddress = ref.read(selectedAddressProvider);
    if (_isDelivery && selectedAddress == null) {
      _showMessage('Please select a delivery location.');
      return;
    }

    final deliveryAddressText = !_isDelivery
        ? null
        : selectedAddress?.fullAddress;

    final cartItems = ref.read(cartProvider);

    final order = ref.read(orderProvider.notifier).placeOrder(
          cartItems: cartItems,
          total: _total,
          deliveryAddress: deliveryAddressText,
          contactPhone: _phoneController.text.trim(),
          orderType: _orderType.label,
          scheduledFor: _asap ? 'ASAP' : _scheduledTime?.format(context),
          notes: _notesController.text.trim(),
          paymentMethod: _payment.label,
        );

    ref.read(cartProvider.notifier).clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order placed successfully!'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderTrackingScreen(orderId: order.id),
      ),
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final savedAddresses = ref.watch(savedAddressesProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: _background,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Order Type Section
            _section(
              'Order type',
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<OrderType>(
                  style: _segmentStyle,
                  segments: [
                    for (final type in OrderType.values)
                      ButtonSegment(
                        value: type,
                        label: Text(type.label),
                        icon: Icon(type.icon, size: 14),
                      ),
                  ],
                  selected: {_orderType},
                  onSelectionChanged: (s) =>
                      setState(() => _orderType = s.first),
                ),
              ),
            ),

            // Delivery Address / Location Feature Section
            if (_isDelivery)
              _section(
                'Delivery Location',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Address Choice Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final addr in savedAddresses) ...[
                            ChoiceChip(
                              label: Text('${addr.label} · ${addr.district}'),
                              selected: selectedAddress?.id == addr.id,
                              onSelected: (_) => ref
                                  .read(selectedAddressIdProvider.notifier)
                                  .state = addr.id,
                              selectedColor: _accent,
                              labelStyle: TextStyle(
                                color: selectedAddress?.id == addr.id
                                    ? Colors.white
                                    : _ink,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              backgroundColor: _background,
                              side: BorderSide.none,
                              showCheckmark: false,
                            ),
                            const SizedBox(width: 8),
                          ],
                          ActionChip(
                            avatar: const Icon(
                              Icons.add_location_alt_outlined,
                              size: 16,
                              color: _accent,
                            ),
                            label: const Text('+ Pick on Map'),
                            onPressed: () => _openLocationPicker(),
                            backgroundColor: const Color(0xFFE7EDE5),
                            labelStyle: const TextStyle(
                              color: _accent,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Active Selected Address Details Card
                    if (selectedAddress != null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFDCE4DB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _accent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            selectedAddress.label,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: _ink,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${selectedAddress.latitude.toStringAsFixed(4)}° N, ${selectedAddress.longitude.toStringAsFixed(4)}° E',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: _muted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        selectedAddress.streetAddress,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: _ink,
                                        ),
                                      ),
                                      Text(
                                        '${selectedAddress.district}, ${selectedAddress.city}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: _muted,
                                        ),
                                      ),
                                      if (selectedAddress
                                              .apartmentDetails !=
                                          null)
                                        Text(
                                          selectedAddress.apartmentDetails!,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: _accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _openLocationPicker(
                                    editAddress: selectedAddress,
                                  ),
                                  icon: const Icon(Icons.edit_location_alt,
                                      size: 16),
                                  label: const Text(
                                    'Adjust Location / Details',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _accent,
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => _openLocationPicker(),
                                  icon: const Icon(Icons.map, size: 16),
                                  label: const Text(
                                    'Change Location',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _accent,
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            // Contact Phone Section
            _section(
              'Contact phone',
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration('So the restaurant can call you'),
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  return digits.length < 8
                      ? 'Enter a valid phone number'
                      : null;
                },
              ),
            ),

            // When / Scheduled Time
            _section(
              'When',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('ASAP'),
                        selected: _asap,
                        onSelected: (_) => setState(() => _asap = true),
                        selectedColor: _accent,
                        labelStyle: TextStyle(
                          color: _asap ? Colors.white : _ink,
                        ),
                        backgroundColor: _background,
                        side: BorderSide.none,
                        showCheckmark: false,
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Pick a time'),
                        selected: !_asap,
                        onSelected: (_) => setState(() => _asap = false),
                        selectedColor: _accent,
                        labelStyle: TextStyle(
                          color: !_asap ? Colors.white : _ink,
                        ),
                        backgroundColor: _background,
                        side: BorderSide.none,
                        showCheckmark: false,
                      ),
                    ],
                  ),
                  if (!_asap) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule, size: 18),
                      label: Text(
                        _scheduledTime == null
                            ? 'Choose a time'
                            : 'Today at ${_scheduledTime!.format(context)}',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _accent,
                        side: const BorderSide(color: Color(0xFFDCE4DB)),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Notes
            _section(
              'Order notes',
              TextField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 200,
                decoration: _inputDecoration(
                  'e.g. no onions, ring the bell twice',
                ),
              ),
            ),

            // Payment Method
            _section(
              'Payment method',
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<PaymentMethod>(
                  style: _segmentStyle,
                  segments: [
                    for (final method in PaymentMethod.values)
                      ButtonSegment(
                        value: method,
                        label: Text(method.label),
                        icon: Icon(method.icon, size: 18),
                      ),
                  ],
                  selected: {_payment},
                  onSelectionChanged: (s) => setState(() => _payment = s.first),
                ),
              ),
            ),

            // Summary Section
            _section(
              'Summary',
              Column(
                children: [
                  for (final line in widget.lines)
                    _summaryRow(
                      '${line.quantity} × ${line.name}',
                      '\$${line.total.toStringAsFixed(2)}',
                    ),
                  if (_isDelivery)
                    _summaryRow(
                      'Delivery fee',
                      '\$${_deliveryFee.toStringAsFixed(2)}',
                    ),
                  const Divider(height: 24),
                  _summaryRow(
                    'Total',
                    '\$${_total.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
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
                onPressed: _placeOrder,
                child: Text('Place order · \$${_total.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle get _segmentStyle => SegmentedButton.styleFrom(
        selectedBackgroundColor: _accent,
        selectedForegroundColor: Colors.white,
        foregroundColor: _ink,
        side: BorderSide.none,
        backgroundColor: Colors.white,
      );

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 14),
      filled: true,
      fillColor: _background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      color: _ink,
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
