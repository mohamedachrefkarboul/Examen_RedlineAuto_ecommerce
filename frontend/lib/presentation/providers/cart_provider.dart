import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item_model.dart';
import 'car_list_provider.dart'; // imports apiServiceProvider

class CartNotifier extends AsyncNotifier<List<CartItemModel>> {
  @override
  FutureOr<List<CartItemModel>> build() async {
    final apiService = ref.watch(apiServiceProvider);
    // Since getCart requires user session, if session isn't loaded yet we return empty list
    try {
      return await apiService.getCart();
    } catch (_) {
      return [];
    }
  }

  Future<void> addItem(int carId, int quantity) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final apiService = ref.read(apiServiceProvider);
      return apiService.addToCart(carId, quantity);
    });
  }

  Future<void> removeItem(int itemId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final apiService = ref.read(apiServiceProvider);
      return apiService.removeFromCart(itemId);
    });
  }

  Future<void> clearCartAndCheckout() async {
    final cartItems = state.value ?? [];
    if (cartItems.isEmpty) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final apiService = ref.read(apiServiceProvider);
      await apiService.checkout(cartItems);
      return <CartItemModel>[];
    });
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, List<CartItemModel>>(() {
  return CartNotifier();
});
