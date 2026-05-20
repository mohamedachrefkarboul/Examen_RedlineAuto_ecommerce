import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // flutter_local_notifications does not support web — skip init on web
    if (kIsWeb) return;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);

    // Request notification permission for Android 13+
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
  }

  // User preference switches
  bool orderUpdates = true;
  bool newListings = true;
  bool promotions = false;
  bool priceDrops = true;

  Future<void> showPaymentNotification({
    required String carName,
    required double amount,
    required String paymentMethod,
  }) async {
    if (kIsWeb || !orderUpdates) return;
    await _plugin.show(
      1,
      '✅ Payment Confirmed!',
      '$carName — ${amount.toStringAsFixed(0)} TND paid via $paymentMethod',
      _notifDetails(channelId: 'payment', channelName: 'Payments'),
    );
  }

  Future<void> showOrderStatusNotification({
    required int orderId,
    required String carName,
    required String status,
  }) async {
    if (kIsWeb || !orderUpdates) return;
    final (icon, body) = _statusMessage(status);
    await _plugin.show(
      orderId,
      '$icon Order Update',
      '$carName — $body',
      _notifDetails(channelId: 'orders', channelName: 'Order Status'),
    );
  }

  Future<void> showNewListingNotification({
    required String brand,
    required String model,
    required double price,
  }) async {
    if (kIsWeb || !newListings) return;
    await _plugin.show(
      300,
      '🚗 New Car Listed!',
      '$brand $model — ${price.toStringAsFixed(0)} TND is now available in the catalog.',
      _notifDetails(channelId: 'listings', channelName: 'New Listings'),
    );
  }

  Future<void> showPriceDropNotification({
    required String brand,
    required String model,
    required double oldPrice,
    required double newPrice,
  }) async {
    if (kIsWeb || !priceDrops) return;
    final drop = ((oldPrice - newPrice) / oldPrice * 100).toStringAsFixed(0);
    await _plugin.show(
      400,
      '📉 Price Drop Alert!',
      '$brand $model dropped by $drop%! Now ${newPrice.toStringAsFixed(0)} TND.',
      _notifDetails(channelId: 'price_drops', channelName: 'Price Drops'),
    );
  }

  Future<void> showGenericNotification({
    required String title,
    required String body,
    int id = 999,
  }) async {
    if (kIsWeb) return;
    await _plugin.show(
      id,
      title,
      body,
      _notifDetails(channelId: 'general', channelName: 'General'),
    );
  }

  (String, String) _statusMessage(String status) {
    switch (status) {
      case 'CONFIRMED':
        return ('📋', 'Your order has been confirmed by the dealership.');
      case 'PREPARING':
        return ('🔧', 'Your vehicle is being prepared for delivery.');
      case 'ON_THE_WAY':
        return ('🚚', 'Your vehicle is on the way to you!');
      case 'DELIVERED':
        return ('🎉', 'Your vehicle has been delivered. Enjoy the ride!');
      default:
        return ('📌', 'Your order status has been updated.');
    }
  }

  NotificationDetails _notifDetails(
      {required String channelId, required String channelName}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Redline app $channelName notifications',
        importance: Importance.max,
        priority: Priority.high,
        styleInformation: const BigTextStyleInformation(''),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }
}
