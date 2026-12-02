// lib/screens/orders/order_detail_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Order order = widget.order;
  Timer? _timer;
  DateTime? lastChecked;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _reload();
    // Check the status every 15 seconds while this screen is open.
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _reload(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _reload({bool silent = false}) async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final row = await supabase.from('orders')
          .select('*, order_items(*)').eq('id', widget.order.id).single();
      if (!mounted) return;
      final updated = Order.fromJson(row);
      if (updated.status != order.status) {
        showMessage(context, 'Status updated: ${updated.status}');
      }
      setState(() {
        order = updated;
        lastChecked = DateTime.now();
      });
    } catch (e) {
      if (!silent && mounted) showMessage(context, friendlyError(e));
    } finally {
      _refreshing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Request #${order.shortId}'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh request', onPressed: _reload),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Text('Status', style: text.titleLarge),
            const Spacer(),
            StatusChip(status: order.status),
          ]),
          if (lastChecked != null)
            Text('Last checked ${DateFormatHelper.time(lastChecked!)}', style: text.bodySmall),
          const SizedBox(height: 12),
          StatusTracker(status: order.status),
          const Divider(height: 32),
          Text('Placed on ${formatDate(order.createdAt)}', style: text.bodyMedium),
          const SizedBox(height: 12),
          Text('Items', style: text.titleLarge),
          for (final it in order.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(it.productName),
              subtitle: Text('${it.quantity} x ${money(it.unitPrice)}'),
              trailing: Text(money(it.subtotal)),
            ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text(money(order.totalAmount),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ]),
      ),
    );
  }
}

class DateFormatHelper {
  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
}

const _stepInfo = {
  'Pending': 'Sent to the seller',
  'Accepted': 'The seller accepted your request',
  'Ready': 'Ready for pickup',
  'Completed': 'Done. Thank you!',
};

class StatusTracker extends StatelessWidget {
  final String status;
  const StatusTracker({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final current = orderSteps.indexWhere((s) => s.toLowerCase() == status.toLowerCase());
    return Column(children: [
      for (var i = 0; i < orderSteps.length; i++)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Icon(i <= current ? Icons.check_circle : Icons.radio_button_unchecked,
                color: i <= current ? statusColor(orderSteps[i]) : Colors.grey),
            if (i < orderSteps.length - 1)
              Container(width: 2, height: 28,
                  color: i < current ? statusColor(orderSteps[i + 1]) : Colors.grey.shade300),
          ]),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(orderSteps[i], style: TextStyle(
                    fontWeight: i == current ? FontWeight.bold : FontWeight.normal,
                    color: i <= current ? null : Colors.grey)),
                if (i == current)
                  Text(_stepInfo[orderSteps[i]] ?? '',
                      style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ),
        ]),
    ]);
  }
}
