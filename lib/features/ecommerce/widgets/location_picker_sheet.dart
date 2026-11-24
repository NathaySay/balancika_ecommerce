import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';

class LocationPickerSheet extends ConsumerStatefulWidget {
  final AddressModel? initialAddress;

  const LocationPickerSheet({super.key, this.initialAddress});

  static Future<AddressModel?> show(
    BuildContext context, {
    AddressModel? initialAddress,
  }) {
    return showModalBottomSheet<AddressModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(initialAddress: initialAddress),
    );
  }

  @override
  ConsumerState<LocationPickerSheet> createState() =>
      _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<LocationPickerSheet> {
  static const _accent = Color(0xFF55745B);
  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);
  static const _bg = Color(0xFFF7F7F2);

  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _streetController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _noteController = TextEditingController();

  String _selectedLabel = 'Home';
  String _selectedDistrict = 'Boeng Keng Kang 1';
  String _selectedCity = 'Phnom Penh';
  double _latitude = 11.5564;
  double _longitude = 104.9282;

  bool _isLocating = false;
  String _searchQuery = '';

  static const _popularDistricts = [
    {
      'name': 'Boeng Keng Kang 1',
      'city': 'Phnom Penh',
      'lat': 11.5564,
      'lng': 104.9282,
    },
    {
      'name': 'Tuol Tom Poung (Russian Market)',
      'city': 'Phnom Penh',
      'lat': 11.5412,
      'lng': 104.9189,
    },
    {
      'name': 'Daun Penh (Riverside)',
      'city': 'Phnom Penh',
      'lat': 11.5714,
      'lng': 104.9295,
    },
    {
      'name': 'Toul Kork',
      'city': 'Phnom Penh',
      'lat': 11.5732,
      'lng': 104.8961,
    },
    {
      'name': 'Koh Pich (Diamond Island)',
      'city': 'Phnom Penh',
      'lat': 11.5492,
      'lng': 104.9390,
    },
    {
      'name': 'Sen Sok',
      'city': 'Phnom Penh',
      'lat': 11.5950,
      'lng': 104.8680,
    },
    {
      'name': 'Chroy Changvar',
      'city': 'Phnom Penh',
      'lat': 11.5980,
      'lng': 104.9350,
    },
  ];

  static const _labels = ['Home', 'Work', 'Condo', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null) {
      final addr = widget.initialAddress!;
      _selectedLabel = addr.label;
      _streetController.text = addr.streetAddress;
      _selectedDistrict = addr.district;
      _selectedCity = addr.city;
      _apartmentController.text = addr.apartmentDetails ?? '';
      _noteController.text = addr.note ?? '';
      _latitude = addr.latitude;
      _longitude = addr.longitude;
    } else {
      _streetController.text = 'St. 288, House #14';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _streetController.dispose();
    _apartmentController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _detectCurrentLocation() async {
    setState(() => _isLocating = true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() {
      _isLocating = false;
      _selectedDistrict = 'Boeng Keng Kang 1';
      _selectedCity = 'Phnom Penh';
      _streetController.text = 'St 310, Near BKK Market';
      _latitude = 11.5542;
      _longitude = 104.9255;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('GPS Location detected: BKK 1, Phnom Penh'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onSelectDistrict(Map<String, dynamic> district) {
    setState(() {
      _selectedDistrict = district['name'] as String;
      _selectedCity = district['city'] as String;
      _latitude = district['lat'] as double;
      _longitude = district['lng'] as double;
    });
  }

  void _saveLocation() {
    if (!_formKey.currentState!.validate()) return;

    final newAddress = AddressModel(
      id: widget.initialAddress?.id ??
          'addr-${DateTime.now().millisecondsSinceEpoch}',
      label: _selectedLabel,
      streetAddress: _streetController.text.trim(),
      district: _selectedDistrict,
      city: _selectedCity,
      apartmentDetails: _apartmentController.text.trim().isEmpty
          ? null
          : _apartmentController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      isDefault: true,
    );

    if (widget.initialAddress != null) {
      ref.read(savedAddressesProvider.notifier).updateAddress(newAddress);
    } else {
      ref.read(savedAddressesProvider.notifier).addAddress(newAddress);
    }

    ref.read(selectedAddressIdProvider.notifier).state = newAddress.id;
    Navigator.pop(context, newAddress);
  }

  List<Map<String, dynamic>> get _filteredDistricts {
    if (_searchQuery.trim().isEmpty) return _popularDistricts;
    return _popularDistricts
        .where((d) => (d['name'] as String)
            .toLowerCase()
            .contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Delivery Location',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: _muted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // GPS Detect Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLocating ? null : _detectCurrentLocation,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _accent,
                    side: const BorderSide(color: Color(0xFFDCE4DB)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isLocating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _accent,
                          ),
                        )
                      : const Icon(Icons.my_location, color: _accent),
                  label: Text(
                    _isLocating
                        ? 'Locating GPS position...'
                        : 'Use Current Location (GPS)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Visual Map Preview Widget
              Container(
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDE6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDCE4DB)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Styled map grid background lines
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.15,
                        child: CustomPaint(
                          painter: _MapGridPainter(),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: _accent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$_selectedDistrict, $_selectedCity (${_latitude.toStringAsFixed(4)}°N, ${_longitude.toStringAsFixed(4)}°E)',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Search District / Place
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search district or landmark in Phnom Penh...',
                  hintStyle: const TextStyle(color: _muted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: _muted),
                  filled: true,
                  fillColor: _bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Popular Districts Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final d in _filteredDistricts) ...[
                      ChoiceChip(
                        label: Text(d['name'] as String),
                        selected: _selectedDistrict == d['name'],
                        onSelected: (_) => _onSelectDistrict(d),
                        selectedColor: _accent,
                        labelStyle: TextStyle(
                          color: _selectedDistrict == d['name']
                              ? Colors.white
                              : _ink,
                          fontSize: 12,
                        ),
                        backgroundColor: _bg,
                        side: BorderSide.none,
                        showCheckmark: false,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Address Details Form
              const Text(
                'Label as',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final label in _labels) ...[
                    Expanded(
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _selectedLabel == label
                                  ? Colors.white
                                  : _ink,
                            ),
                          ),
                        ),
                        selected: _selectedLabel == label,
                        onSelected: (_) =>
                            setState(() => _selectedLabel = label),
                        selectedColor: _accent,
                        backgroundColor: _bg,
                        side: BorderSide.none,
                        showCheckmark: false,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _streetController,
                decoration: _inputDeco('Street address, house/building #'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Please enter street address'
                    : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _apartmentController,
                decoration:
                    _inputDeco('Apartment, floor, unit # (optional)'),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _noteController,
                decoration:
                    _inputDeco('Delivery note for rider (optional)'),
              ),
              const SizedBox(height: 20),

              // Save Button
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
                  onPressed: _saveLocation,
                  child: const Text(
                    'Confirm Location & Select',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 13),
      filled: true,
      fillColor: _bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF55745B)
      ..strokeWidth = 1.0;

    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
