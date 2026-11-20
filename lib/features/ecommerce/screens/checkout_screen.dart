import 'package:material_ui/material_ui.dart';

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

class CheckoutScreen extends StatefulWidget {
  final List<CheckoutLine> lines;

  const CheckoutScreen({super.key, required this.lines});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);
  static const _accent = Color(0xFF55745B);
  static const _background = Color(0xFFF7F7F2);
  static const _deliveryFee = 3.00;

  // Replace with addresses loaded from the user's account.
  static const _savedAddresses = [
    'Home · 12 Riverside Ave, Apt 4B',
    'Office · 45 Market St, Floor 3',
  ];

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _newAddressController = TextEditingController();
  final _notesController = TextEditingController();

  OrderType _orderType = OrderType.pickup;
  int _addressIndex = 0; // equals _savedAddresses.length for a new address
  bool _asap = true;
  TimeOfDay? _scheduledTime;
  PaymentMethod _payment = PaymentMethod.cash;

  bool get _isNewAddress => _addressIndex == _savedAddresses.length;
  bool get _isDelivery => _orderType == OrderType.delivery;

  double get _subtotal => widget.lines.fold(0.0, (sum, l) => sum + l.total);
  double get _deliveryCharge => _isDelivery ? _deliveryFee : 0;
  double get _total => _subtotal + _deliveryCharge;

  @override
  void dispose() {
    _phoneController.dispose();
    _newAddressController.dispose();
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

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;

    if (!_asap && _scheduledTime == null) {
      _showMessage('Please choose a time for your order.');
      return;
    }

    final address = !_isDelivery
        ? null
        : _isNewAddress
        ? _newAddressController.text.trim()
        : _savedAddresses[_addressIndex];

    // Send this payload to your backend here.
    final order = {
      'type': _orderType.name,
      'address': address,
      'phone': _phoneController.text.trim(),
      'scheduledFor': _asap ? 'ASAP' : _scheduledTime?.format(context),
      'notes': _notesController.text.trim(),
      'payment': _payment.name,
      'total': _total,
      'items': [
        for (final l in widget.lines)
          {'name': l.name, 'quantity': l.quantity, 'total': l.total},
      ],
    };
    debugPrint('Order placed: $order');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order placed. Enjoy your meal!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context, true);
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

            if (_isDelivery)
              _section(
                'Delivery address',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _savedAddresses.length; i++)
                          ChoiceChip(
                            label: Text(_savedAddresses[i]),
                            selected: _addressIndex == i,
                            onSelected: (_) =>
                                setState(() => _addressIndex = i),
                            selectedColor: _accent,
                            labelStyle: TextStyle(
                              color: _addressIndex == i ? Colors.white : _ink,
                              fontSize: 12,
                            ),
                            backgroundColor: _background,
                            side: BorderSide.none,
                            showCheckmark: false,
                          ),
                        ChoiceChip(
                          label: const Text('+ New address'),
                          selected: _isNewAddress,
                          onSelected: (_) => setState(
                            () => _addressIndex = _savedAddresses.length,
                          ),
                          selectedColor: _accent,
                          labelStyle: TextStyle(
                            color: _isNewAddress ? Colors.white : _ink,
                            fontSize: 12,
                          ),
                          backgroundColor: _background,
                          side: BorderSide.none,
                          showCheckmark: false,
                        ),
                      ],
                    ),
                    if (_isNewAddress) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newAddressController,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                          'Street, building, apartment, city',
                        ),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Enter your delivery address'
                            : null,
                      ),
                    ],
                  ],
                ),
              ),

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
