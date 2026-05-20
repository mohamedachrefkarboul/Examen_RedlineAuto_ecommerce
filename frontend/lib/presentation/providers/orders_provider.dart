import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/notification_service.dart';

// --- Order Status Enum ---
enum OrderStatus { processing, confirmed, preparing, onTheWay, delivered }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing Vehicle';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }

  String get apiKey {
    switch (this) {
      case OrderStatus.processing:
        return 'PROCESSING';
      case OrderStatus.confirmed:
        return 'CONFIRMED';
      case OrderStatus.preparing:
        return 'PREPARING';
      case OrderStatus.onTheWay:
        return 'ON_THE_WAY';
      case OrderStatus.delivered:
        return 'DELIVERED';
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.processing:
        return Icons.hourglass_top_rounded;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case OrderStatus.preparing:
        return Icons.build_circle_outlined;
      case OrderStatus.onTheWay:
        return Icons.local_shipping_rounded;
      case OrderStatus.delivered:
        return Icons.verified_rounded;
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.processing:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.preparing:
        return Colors.amber;
      case OrderStatus.onTheWay:
        return Colors.deepPurple;
      case OrderStatus.delivered:
        return Colors.greenAccent;
    }
  }
}

// --- Order Model ---
class OrderModel {
  final int id;
  final String carName;
  final String carBrand;
  final String imageUrl;
  final double totalAmount;
  final String paymentMethod;
  final DateTime createdAt;
  OrderStatus status;

  OrderModel({
    required this.id,
    required this.carName,
    required this.carBrand,
    required this.imageUrl,
    required this.totalAmount,
    required this.paymentMethod,
    required this.createdAt,
    required this.status,
  });
}

// --- Orders Provider ---
class OrdersNotifier extends StateNotifier<List<OrderModel>> {
  OrdersNotifier() : super([]);

  void addOrder({
    required String carName,
    required String carBrand,
    required String imageUrl,
    required double totalAmount,
    required String paymentMethod,
  }) {
    final order = OrderModel(
      id: Random().nextInt(99999),
      carName: carName,
      carBrand: carBrand,
      imageUrl: imageUrl,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      status: OrderStatus.processing,
    );
    state = [order, ...state];

    // Simulate progressive status updates
    _simulateStatusProgression(order.id);
  }

  void _simulateStatusProgression(int orderId) async {
    final steps = [
      (const Duration(seconds: 5), OrderStatus.confirmed),
      (const Duration(seconds: 12), OrderStatus.preparing),
      (const Duration(seconds: 20), OrderStatus.onTheWay),
    ];

    for (final (delay, nextStatus) in steps) {
      await Future.delayed(delay);
      _updateStatus(orderId, nextStatus);
    }
  }

  void _updateStatus(int orderId, OrderStatus newStatus) {
    state = [
      for (final o in state)
        if (o.id == orderId)
          OrderModel(
            id: o.id,
            carName: o.carName,
            carBrand: o.carBrand,
            imageUrl: o.imageUrl,
            totalAmount: o.totalAmount,
            paymentMethod: o.paymentMethod,
            createdAt: o.createdAt,
            status: newStatus,
          )
        else
          o,
    ];

    // Find the order and send notification
    final order = state.firstWhere((o) => o.id == orderId);
    NotificationService().showOrderStatusNotification(
      orderId: orderId,
      carName: '${order.carBrand} ${order.carName}',
      status: newStatus.apiKey,
    );
  }

  void markDelivered(int orderId) {
    _updateStatus(orderId, OrderStatus.delivered);
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, List<OrderModel>>((ref) {
  return OrdersNotifier();
});
