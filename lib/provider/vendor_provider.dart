import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vendor_store/models/vendor.dart';

// StateNotifier : StateNotifier is class provide by Riverpod package that helps in
// managing the state, it is also designed to notify listeners about the state changes
class VendorProvider extends StateNotifier<Vendor?> {
  VendorProvider()
    : super(
        Vendor(
          id: '',
          fullName: '',
          email: '',
          state: '',
          city: '',
          locality: '',
          role: '',
          password: '',
        ),
      );

  // Getter method to extract the value from an object
  Vendor? get vendor => state;

  // Method to set Vendor user state from json
  // Purpose : Update the user state base on json string representation of the vendor user object to dart object
  // so that we can use it with in the application

  void setVendor(String vendorjson) {
    state = Vendor.fromJson(vendorjson);
  }

  // Method to clear the vendor user state
  void signOut() {
    state = null;
  }
}

// make the data accisible with in the application
final vendorProvider = StateNotifierProvider<VendorProvider, Vendor?>((ref) {
  return VendorProvider();
});
