import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/car_model.dart';
import '../providers/car_list_provider.dart';
import '../providers/cart_provider.dart';
import 'car_detail_screen.dart';
import 'cart_screen.dart';
import 'sell_car_screen.dart';

class CarListScreen extends ConsumerStatefulWidget {
  final String conditionFilter; // 'ALL', 'NEW', 'USED'
  const CarListScreen({super.key, this.conditionFilter = 'ALL'});

  @override
  ConsumerState<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends ConsumerState<CarListScreen> {
  String _searchQuery = '';
  String _selectedBrand = 'All';
  String _selectedCategory = 'All';

  final List<String> _brands = [
    'All',
    'Tesla',
    'Porsche',
    'Audi',
    'BMW',
    'Mercedes-AMG'
  ];

  final List<String> _categories = [
    'All',
    'Pickup',
    'Muscle',
    'SUV',
    'Sedan',
    'Sport'
  ];

  @override
  Widget build(BuildContext context) {
    final carListAsync = ref.watch(carListProvider);
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C), // Carbon Black
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE50914),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SellCarScreen()),
          );
        },
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text(
          'SELL CAR',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: Colors.white,
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16161C),
        elevation: 0,
        title: Text(
          widget.conditionFilter == 'USED'
              ? 'USED MARKETPLACE'
              : (widget.conditionFilter == 'NEW' ? 'NEW INVENTORY' : 'REDLINE LUXURY'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFE50914)),
            onPressed: () => ref.read(carListProvider.notifier).refresh(),
          ),
          // Interactive Cart Badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              ),
              cartAsync.when(
                data: (items) => items.isEmpty
                    ? const SizedBox.shrink()
                    : Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${items.fold(0, (sum, item) => sum + item.quantity)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF22222A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search premium cars...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54),
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),
            ),
          ),

          // 2. Selector Chips
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: widget.conditionFilter == 'USED' ? _categories.length : _brands.length,
              itemBuilder: (context, index) {
                final filterText = widget.conditionFilter == 'USED' ? _categories[index] : _brands[index];
                final isSelected = widget.conditionFilter == 'USED'
                    ? _selectedCategory == filterText
                    : _selectedBrand == filterText;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      filterText,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFFE50914),
                    backgroundColor: const Color(0xFF22222A),
                    onSelected: (selected) {
                      setState(() {
                        if (widget.conditionFilter == 'USED') {
                          _selectedCategory = filterText;
                        } else {
                          _selectedBrand = filterText;
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // 3. Grid List of Cars
          Expanded(
            child: carListAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: const Color(0xFFE50914)),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off_rounded, color: Colors.redAccent, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to connect to server: $err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                        onPressed: () => ref.read(carListProvider.notifier).refresh(),
                        child: const Text('Try Again', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
              data: (cars) {
                final filteredCars = cars.where((car) {
                  final matchesSearch = car.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      car.model.toLowerCase().contains(_searchQuery.toLowerCase());
                  
                  final matchesCondition = widget.conditionFilter == 'ALL' ||
                      (car.carCondition?.toUpperCase() ?? 'NEW') == widget.conditionFilter;

                  final matchesCategoryOrBrand = widget.conditionFilter == 'USED'
                      ? (_selectedCategory == 'All' ||
                          (car.category?.toLowerCase() ?? _inferCategory(car).toLowerCase()) == _selectedCategory.toLowerCase())
                      : (_selectedBrand == 'All' || car.brand.toLowerCase() == _selectedBrand.toLowerCase());

                  return matchesSearch && matchesCondition && matchesCategoryOrBrand;
                }).toList();

                if (filteredCars.isEmpty) {
                  return const Center(
                    child: Text(
                      'No matching vehicles found.',
                      style: TextStyle(color: Colors.white38, fontSize: 16),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Showing ${filteredCars.length} elite vehicles',
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16161C),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              children: const [
                                Text('Newest First', style: TextStyle(color: Colors.white, fontSize: 12)),
                                SizedBox(width: 4),
                                Icon(Icons.keyboard_arrow_down, color: Colors.white54, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(

                  child: RefreshIndicator(
                    backgroundColor: const Color(0xFF22222A),
                    color: const Color(0xFFE50914),
                    onRefresh: () => ref.read(carListProvider.notifier).refresh(),
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 :
                                        MediaQuery.of(context).size.width > 800 ? 3 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 280,
                      ),
                      itemCount: filteredCars.length,
                      itemBuilder: (context, index) {
                        final car = filteredCars[index];
                        final imageUrl = car.images.isNotEmpty
                            ? car.images.first.imageUrl
                            : 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80';

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CarDetailScreen(car: car),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF16161C),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withOpacity(0.05)),
                            ),
                             child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Image section - fixed height 150px
                                SizedBox(
                                  height: 150,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          topRight: Radius.circular(16),
                                        ),
                                        child: Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              const Center(child: Icon(Icons.directions_car, color: Colors.white38, size: 40)),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            (car.carCondition == 'USED') ? 'AVAILABLE' : 'PREMIUM',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Info section - remaining space
                                Expanded(
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF121216),
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(16),
                                        bottomRight: Radius.circular(16),
                                      ),
                                    ),
                                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          car.brand.toUpperCase(),
                                          style: const TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${car.model} ${car.year}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${car.price.toStringAsFixed(0)} TND',
                                          style: const TextStyle(color: Colors.orangeAccent, fontSize: 13, fontWeight: FontWeight.w900),
                                        ),
                                        const Divider(color: Colors.white10, height: 12),
                                        Row(
                                          children: [
                                            Icon(Icons.speed_outlined, color: const Color(0xFFE50914), size: 11),
                                            const SizedBox(width: 3),
                                            Expanded(
                                              child: Text(
                                                '${car.kilometrage ?? 0} km',
                                                style: const TextStyle(color: Colors.white60, fontSize: 10),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Icon(Icons.settings_outlined, color: const Color(0xFFE50914), size: 11),
                                            const SizedBox(width: 3),
                                            Text(
                                              car.transmission ?? 'Auto',
                                              style: const TextStyle(color: Colors.white60, fontSize: 10),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
            ),
          ),
        ],
      ),
    );
  }

  Widget _specChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF22222A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE50914), size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _inferCategory(CarModel car) {
    final model = car.model.toLowerCase();
    final brand = car.brand.toLowerCase();
    final desc = (car.description ?? '').toLowerCase();

    if (model.contains('raptor') || model.contains('r1t') || model.contains('pickup') || desc.contains('pickup') || desc.contains('truck')) {
      return 'Pickup';
    } else if (model.contains('defender') || model.contains('suv') || desc.contains('suv') || desc.contains('off-road')) {
      return 'SUV';
    } else if (model.contains('mustang') || model.contains('challenger') || model.contains('charger') || model.contains('camaro') || desc.contains('muscle')) {
      return 'Muscle';
    } else if (model.contains('plaid') || model.contains('rs e-tron') || model.contains('s-class') || model.contains('sedan') || desc.contains('sedan')) {
      return 'Sedan';
    } else if (brand.contains('porsche') || brand.contains('ferrari') || model.contains('m4') || model.contains('gt coupe') || desc.contains('sports car') || desc.contains('sport')) {
      return 'Sport';
    }
    return 'Sedan'; // fallback
  }
}
