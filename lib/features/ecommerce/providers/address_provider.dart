import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/address.dart';

class AddressNotifier extends StateNotifier<List<AddressModel>> {
  AddressNotifier()
      : super(const [
          AddressModel(
            id: 'addr-1',
            label: 'Home',
            streetAddress: '12 Riverside Ave',
            district: 'Boeng Keng Kang 1',
            city: 'Phnom Penh',
            apartmentDetails: 'Apt 4B, Floor 4',
            note: 'Ring bell twice',
            latitude: 11.5564,
            longitude: 104.9282,
            isDefault: true,
          ),
          AddressModel(
            id: 'addr-2',
            label: 'Work',
            streetAddress: 'Vattanac Capital Tower, Monivong Blvd',
            district: 'Daun Penh',
            city: 'Phnom Penh',
            apartmentDetails: 'Floor 18, Suite 1802',
            note: 'Leave with reception',
            latitude: 11.5714,
            longitude: 104.9195,
          ),
          AddressModel(
            id: 'addr-3',
            label: 'Condo',
            streetAddress: 'Koh Pich St',
            district: 'Diamond Island',
            city: 'Phnom Penh',
            apartmentDetails: 'Building B, Unit 1205',
            latitude: 11.5492,
            longitude: 104.9390,
          ),
        ]);

  void addAddress(AddressModel address) {
    state = [...state, address];
  }

  void updateAddress(AddressModel updatedAddress) {
    state = [
      for (final addr in state)
        if (addr.id == updatedAddress.id) updatedAddress else addr,
    ];
  }

  void deleteAddress(String id) {
    state = state.where((addr) => addr.id != id).toList();
  }
}

final savedAddressesProvider =
    StateNotifierProvider<AddressNotifier, List<AddressModel>>((ref) {
  return AddressNotifier();
});

final selectedAddressIdProvider = StateProvider<String?>((ref) {
  final addresses = ref.watch(savedAddressesProvider);
  if (addresses.isEmpty) return null;
  final defaultAddr = addresses.firstWhere(
    (a) => a.isDefault,
    orElse: () => addresses.first,
  );
  return defaultAddr.id;
});

final selectedAddressProvider = Provider<AddressModel?>((ref) {
  final addresses = ref.watch(savedAddressesProvider);
  final selectedId = ref.watch(selectedAddressIdProvider);
  if (addresses.isEmpty) return null;
  return addresses.firstWhere(
    (a) => a.id == selectedId,
    orElse: () => addresses.first,
  );
});
