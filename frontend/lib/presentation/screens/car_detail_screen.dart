import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/models/car_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import 'sell_car_screen.dart';

class CarDetailScreen extends ConsumerStatefulWidget {
  final CarModel car;
  const CarDetailScreen({super.key, required this.car});

  @override
  ConsumerState<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends ConsumerState<CarDetailScreen> {
  int _currentImageIndex = 0;
  bool _isAdding = false;
  int? _currentUserId;
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    final String? userIdStr = await _storage.read(key: 'user_id');
    if (userIdStr != null && mounted) {
      setState(() {
        _currentUserId = int.tryParse(userIdStr);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    // Collect all image URLs or use fallback
    final List<String> imageUrls = car.images.isNotEmpty
        ? car.images.map((i) => i.imageUrl).toList()
        : [
            'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80'
          ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      body: CustomScrollView(
        slivers: [
          // Premium collapsing App Bar with Image Slider
           SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: const Color(0xFF16161C),
            leading: CircleAvatar(
              backgroundColor: Colors.black.withOpacity(0.4),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              if (_currentUserId != null && car.sellerId == _currentUserId)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withOpacity(0.4),
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SellCarScreen(existingCar: car),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.4),
                child: IconButton(
                  icon: Icon(
                    ref.watch(favoritesProvider.notifier).isFavorite(car.id)
                        ? Icons.star
                        : Icons.star_border,
                    color: ref.watch(favoritesProvider.notifier).isFavorite(car.id)
                        ? Colors.amber
                        : Colors.white,
                  ),
                  onPressed: () {
                    ref.read(favoritesProvider.notifier).toggleFavorite(car);
                  },
                ),
              ),
              // Cart icon with live badge
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.4),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                        onPressed: () {
                          // Navigate to Cart tab (index 4 in bottom nav)
                          Navigator.pop(context);
                          // The cart is now tab 4 in the nav
                        },
                      ),
                      Builder(builder: (ctx) {
                        final cartAsync = ref.watch(cartProvider);
                        final count = cartAsync.when(
                          data: (items) => items.fold(0, (s, i) => s + i.quantity),
                          loading: () => 0,
                          error: (_, __) => 0,
                        );
                        if (count == 0) return const SizedBox.shrink();
                        return Positioned(
                          top: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE50914),
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    itemCount: imageUrls.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    itemBuilder: (context, idx) {
                      return Image.network(
                        imageUrls[idx],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[900],
                          child: const Icon(Icons.directions_car_filled,
                              color: Colors.white38, size: 80),
                        ),
                      );
                    },
                  ),
                  // Image dots page indicator
                  if (imageUrls.length > 1)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          imageUrls.length,
                          (idx) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentImageIndex == idx ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentImageIndex == idx
                                  ? const Color(0xFFE50914)
                                  : Colors.white54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Specifications list
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        car.brand.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFE50914),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          fontSize: 14,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'IN STOCK',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    car.model,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2x2 Specifications Grid
                  Row(
                    children: [
                      Expanded(
                          child: _specCard(Icons.bolt_outlined, 'Horsepower',
                              '${car.horsepower ?? "N/A"} HP')),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _specCard(Icons.local_gas_station_outlined, 'Fuel Type',
                              car.fuelType ?? 'N/A')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                          child: _specCard(
                              Icons.calendar_month_outlined, 'Model Year', '${car.year}')),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _specCard(
                              Icons.speed_outlined, 'Transmission', car.transmission ?? 'Automatic')),
                    ],
                  ),
                  if (car.carCondition != null || car.kilometrage != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: _specCard(
                                Icons.info_outline, 'Condition', car.carCondition ?? 'NEW')),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _specCard(
                                Icons.map_outlined, 'Kilometrage', car.kilometrage != null ? '${car.kilometrage} km' : '0 km')),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),

                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    car.description ?? 'No description provided.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 100), // Space for bottom details bar
                ],
              ),
            ),
          ),
        ],
      ),
      // Bottom Price and CTA Bar
      bottomSheet: Container(
        height: 90,
        decoration: BoxDecoration(
          color: const Color(0xFF16161C),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'PRICE',
                  style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${car.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _isAdding
                  ? null
                  : () async {
                      setState(() {
                        _isAdding = true;
                      });

                      try {
                        await ref.read(cartProvider.notifier).addItem(car.id, 1);
                        if (!context.mounted) return;
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.greenAccent[700],
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_outline, color: Colors.white),
                                const SizedBox(width: 12),
                                Text(
                                  'Added ${car.brand} ${car.model} to cart!',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.redAccent,
                            content: Text('Error adding to cart: $e'),
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isAdding = false;
                          });
                        }
                      }
                    },
              child: _isAdding
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'ADD TO CART',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFE50914), size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
