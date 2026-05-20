import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/car_model.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';

/// Provider exposing the single instance of ApiService.
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

/// Notifier class that manages fetching and updating the list of cars.
/// Inherits from AsyncNotifier which natively manages loading, error, and data states.
class CarListNotifier extends AsyncNotifier<List<CarModel>> {
  // Snapshot of previous prices to detect drops
  final Map<int, double> _previousPrices = {};

  @override
  FutureOr<List<CarModel>> build() async {
    final apiService = ref.watch(apiServiceProvider);
    final cars = await apiService.getCars();
    // Record initial prices
    for (final car in cars) {
      _previousPrices[car.id] = car.price;
    }
    return cars;
  }

  /// Manually refresh the car list and detect price drops.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final apiService = ref.read(apiServiceProvider);
      final freshCars = await apiService.getCars();

      // Detect price drops vs previous snapshot
      for (final car in freshCars) {
        final oldPrice = _previousPrices[car.id];
        if (oldPrice != null && car.price < oldPrice) {
          // Price dropped — fire notification
          NotificationService().showPriceDropNotification(
            brand: car.brand,
            model: car.model,
            oldPrice: oldPrice,
            newPrice: car.price,
          );
        }
        // Update snapshot
        _previousPrices[car.id] = car.price;
      }

      return freshCars;
    });
  }
}

/// Global provider for the car list state.
/// Exposes an AsyncValue<List<CarModel>> to UI consumers.
final carListProvider = AsyncNotifierProvider<CarListNotifier, List<CarModel>>(() {
  return CarListNotifier();
});
