import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/car_model.dart';

class FavoritesNotifier extends StateNotifier<List<CarModel>> {
  FavoritesNotifier() : super([]);

  /// Toggle vehicle favorite state
  void toggleFavorite(CarModel car) {
    if (state.any((c) => c.id == car.id)) {
      state = state.where((c) => c.id != car.id).toList();
    } else {
      state = [...state, car];
    }
  }

  /// Check if a vehicle is starred
  bool isFavorite(int carId) {
    return state.any((c) => c.id == carId);
  }
}

/// Global provider managing user's favorite cars list
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<CarModel>>((ref) {
  return FavoritesNotifier();
});
