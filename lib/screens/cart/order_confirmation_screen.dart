// lib/screens/cart/order_confirmation_screen.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final Order order;
  const OrderConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle, size: 100, color: Colors.green),
              const SizedBox(height: 16),
              Text('Request sent!', style: text.headlineSmall),
              const SizedBox(height: 8),
              Text('Request #${order.shortId}', style: text.titleMedium),
              Text('${order.items.length} products, ${money(order.totalAmount)}'),
              const SizedBox(height: 8),
              StatusChip(status: order.status),
              const SizedBox(height: 8),
              const Text('No payment needed. The seller will review your request.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.track_changes),
                label: const Text('Track this request'),
                onPressed: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order))),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Continue shopping'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
