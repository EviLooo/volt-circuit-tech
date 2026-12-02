// lib/screens/orders/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vitrine_app/app.dart';

const orderSteps = ['Pending', 'Accepted', 'Ready', 'Completed'];

Color statusColor(String s) {
  switch (s.toLowerCase()) {
    case 'accepted': return Colors.blue;
    case 'ready': return Colors.orange;
    case 'completed': return Colors.green;
    default: return Colors.grey; // Pending
  }
}

String formatDate(DateTime? d) =>
    d == null ? '' : DateFormat('d MMM yyyy, h:mm a').format(d);

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});
  @override
  Widget build(BuildContext context) => Chip(
        label: Text(status, style: const TextStyle(color: Colors.white)),
        backgroundColor: statusColor(status),
        side: BorderSide.none,
      );
}

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<Order>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Order>> _load() async {
    final rows = await supabase.from('orders')
        .select('*, order_items(*)')
        .order('created_at', ascending: false); // newest first
    return rows.map((j) => Order.fromJson(j)).toList();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final future = _load();
    setState(() {
      _future = future;
    });
    try { await future; } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My requests'), actions: [
        IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: _refresh),
      ]),
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) {
            return ErrorView(message: friendlyError(snap.error!), onRetry: _refresh);
          }
          final orders = snap.data!;
          if (orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [
                SizedBox(height: 120),
                EmptyView(icon: Icons.receipt_long, message: 'No requests yet.\nPull down to refresh.'),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final o = orders[i];
                return Card(
                  child: ListTile(
                    title: Text('Request #${o.shortId}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${formatDate(o.createdAt)}\n'
                        '${o.items.length} products, ${money(o.totalAmount)}'),
                    isThreeLine: true,
                    trailing: StatusChip(status: o.status),
                    onTap: () async {
                      await Navigator.push(context,
                          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: o)));
                      _refresh(); // status may have changed
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
