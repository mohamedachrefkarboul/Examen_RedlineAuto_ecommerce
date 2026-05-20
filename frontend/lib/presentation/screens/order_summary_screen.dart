import 'package:flutter/material.dart';

class OrderSummaryScreen extends StatelessWidget {
  final double totalPaid;
  final int itemCount;

  const OrderSummaryScreen({
    super.key,
    required this.totalPaid,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animated Success Circle Check
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.greenAccent, width: 2),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.greenAccent,
                  size: 64,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'ORDER PLACED!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your luxury vehicle reservation is confirmed. The dealership has been notified to prepare your delivery paperwork.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),

              // Summary Box Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF121216),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.04)),
                ),
                child: Column(
                  children: [
                    _summaryRow('Vehicles Ordered', '$itemCount unit(s)'),
                    const Divider(color: Colors.white10, height: 24),
                    _summaryRow('Total Price Paid', '\$${totalPaid.toStringAsFixed(2)}'),
                    const Divider(color: Colors.white10, height: 24),
                    _summaryRow('Delivery Method', 'Enclosed Trailer Carrier'),
                    const Divider(color: Colors.white10, height: 24),
                    _summaryRow('Status', 'Processing Documents'),
                  ],
                ),
              ),
              const Spacer(),

              // Action button to go back
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE50914),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    // Navigate back to the home catalog screen
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text(
                    'BACK TO CATALOG',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white38, fontSize: 14)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
