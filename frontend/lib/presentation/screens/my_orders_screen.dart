import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/orders_provider.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16161C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Orders',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: orders.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return _OrderCard(order: orders[index]);
              },
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, color: Colors.white12, size: 80),
          const SizedBox(height: 16),
          const Text(
            'No orders yet',
            style: TextStyle(color: Colors.white38, fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your purchased vehicles will appear here',
            style: TextStyle(color: Colors.white24, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF121216),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            // Car Image Header
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                children: [
                  Image.network(
                    order.imageUrl,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 140,
                      color: const Color(0xFF1A1A22),
                      child: const Icon(Icons.directions_car,
                          color: Colors.white24, size: 48),
                    ),
                  ),
                  // Status badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: order.status.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: order.status.color.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(order.status.icon,
                              color: order.status.color, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            order.status.label,
                            style: TextStyle(
                              color: order.status.color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.carBrand.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE50914),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    order.carName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoChip(Icons.payments_outlined, order.paymentMethod),
                      _infoChip(Icons.attach_money,
                          '${order.totalAmount.toStringAsFixed(0)} TND'),
                      _infoChip(Icons.calendar_today_outlined,
                          _formatDate(order.createdAt)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress bar
                  _buildProgressBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: Colors.white38, size: 14),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildProgressBar() {
    final steps = OrderStatus.values;
    final currentIndex = steps.indexOf(order.status);

    return Row(
      children: List.generate(steps.length, (i) {
        final isCompleted = i <= currentIndex;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < steps.length - 1 ? 4 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: isCompleted
                  ? order.status.color
                  : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// ─────────────────────────────────────────
// Order Detail Screen with full timeline
// ─────────────────────────────────────────
class OrderDetailScreen extends ConsumerWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch live updates
    final orders = ref.watch(ordersProvider);
    final liveOrder = orders.firstWhere((o) => o.id == order.id,
        orElse: () => order);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16161C),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Order Details',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          if (liveOrder.status == OrderStatus.onTheWay)
            TextButton(
              onPressed: () =>
                  ref.read(ordersProvider.notifier).markDelivered(order.id),
              child: const Text('Mark Delivered',
                  style: TextStyle(color: Color(0xFFE50914), fontSize: 12)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Car image
            Image.network(
              liveOrder.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: const Color(0xFF1A1A22),
                child: const Icon(Icons.directions_car,
                    color: Colors.white12, size: 64),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    liveOrder.carBrand.toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFFE50914),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2),
                  ),
                  Text(
                    liveOrder.carName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 20),

                  // Order info card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16161C),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      children: [
                        _row('Order ID', '#${liveOrder.id}'),
                        const Divider(color: Colors.white10, height: 20),
                        _row('Payment Method', liveOrder.paymentMethod),
                        const Divider(color: Colors.white10, height: 20),
                        _row('Total Paid',
                            '${liveOrder.totalAmount.toStringAsFixed(0)} TND'),
                        const Divider(color: Colors.white10, height: 20),
                        _row('Order Date',
                            '${liveOrder.createdAt.day}/${liveOrder.createdAt.month}/${liveOrder.createdAt.year}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  const Text(
                    'DELIVERY STATUS',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Timeline
                  ...OrderStatus.values.map((s) =>
                      _TimelineStep(status: s, currentStatus: liveOrder.status)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 14)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final OrderStatus status;
  final OrderStatus currentStatus;

  const _TimelineStep({required this.status, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final allStatuses = OrderStatus.values;
    final isCompleted =
        allStatuses.indexOf(status) <= allStatuses.indexOf(currentStatus);
    final isCurrent = status == currentStatus;
    final isLast = status == OrderStatus.delivered;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isCompleted
                    ? status.color.withValues(alpha: 0.15)
                    : const Color(0xFF1A1A22),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted
                      ? status.color
                      : Colors.white.withValues(alpha: 0.08),
                  width: isCurrent ? 2 : 1,
                ),
              ),
              child: Icon(
                status.icon,
                color: isCompleted ? status.color : Colors.white24,
                size: 18,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted
                    ? status.color.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.06),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style: TextStyle(
                    color: isCompleted ? Colors.white : Colors.white38,
                    fontWeight:
                        isCurrent ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _statusDescription(status),
                  style: TextStyle(
                    color: isCompleted
                        ? Colors.white38
                        : Colors.white.withValues(alpha: 0.15),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _statusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return 'Order received and being reviewed';
      case OrderStatus.confirmed:
        return 'Dealership confirmed your reservation';
      case OrderStatus.preparing:
        return 'Vehicle is being cleaned and prepared';
      case OrderStatus.onTheWay:
        return 'Vehicle is en route to your location';
      case OrderStatus.delivered:
        return 'Vehicle delivered — enjoy your ride!';
    }
  }
}
