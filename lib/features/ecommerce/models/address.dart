class AddressModel {
  final String id;
  final String label; // e.g. 'Home', 'Work', 'Condo'
  final String streetAddress; // e.g. 'St 288, House #45'
  final String district; // e.g. 'Boeng Keng Kang 1'
  final String city; // e.g. 'Phnom Penh'
  final String? apartmentDetails; // e.g. 'Apt 4B, 3rd Floor'
  final String? note; // e.g. 'Leave at front desk'
  final double latitude;
  final double longitude;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.streetAddress,
    required this.district,
    required this.city,
    this.apartmentDetails,
    this.note,
    this.latitude = 11.5564,
    this.longitude = 104.9282,
    this.isDefault = false,
  });

  String get fullAddress {
    final detailsPart =
        (apartmentDetails != null && apartmentDetails!.trim().isNotEmpty)
            ? '$apartmentDetails, '
            : '';
    return '$label · $detailsPart$streetAddress, $district, $city';
  }

  AddressModel copyWith({
    String? id,
    String? label,
    String? streetAddress,
    String? district,
    String? city,
    String? apartmentDetails,
    String? note,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      streetAddress: streetAddress ?? this.streetAddress,
      district: district ?? this.district,
      city: city ?? this.city,
      apartmentDetails: apartmentDetails ?? this.apartmentDetails,
      note: note ?? this.note,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
