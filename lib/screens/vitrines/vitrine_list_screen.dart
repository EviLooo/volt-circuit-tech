// lib/screens/vitrines/vitrine_list_screen.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class VitrineListScreen extends StatefulWidget {
  const VitrineListScreen({super.key});
  @override
  State<VitrineListScreen> createState() => _VitrineListScreenState();
}

class _VitrineListScreenState extends State<VitrineListScreen> {
  late Future<List<Vitrine>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Vitrine>> _load() async {
    final rows = await supabase.from('vitrines').select();
    return rows.map((j) => Vitrine.fromJson(j)).toList();
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() {
      _future = future;
    });
    try { await future; } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vitrines'), actions: [
        IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: 'My profile',
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
        ),
      ]),
      body: FutureBuilder<List<Vitrine>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) {
            return ErrorView(message: friendlyError(snap.error!), onRetry: _refresh);
          }
          final vitrines = snap.data!;
          if (vitrines.isEmpty) {
            return const EmptyView(icon: Icons.storefront, message: 'No vitrines available');
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: vitrines.length,
              itemBuilder: (context, i) => VitrineCard(vitrine: vitrines[i]),
            ),
          );
        },
      ),
    );
  }
}

class VitrineCard extends StatelessWidget {
  final Vitrine vitrine;
  const VitrineCard({super.key, required this.vitrine});

  @override
  Widget build(BuildContext context) {
    final v = vitrine;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => VitrineDetailScreen(vitrine: v))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppImage(url: v.logoUrl, height: 160, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(v.name, style: Theme.of(context).textTheme.titleLarge)),
                Chip(
                  label: Text(v.isActive ? 'Open' : 'Closed'),
                  backgroundColor: v.isActive ? Colors.green.shade100 : Colors.red.shade100,
                ),
              ]),
              Text(v.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.phone, size: 16),
                const SizedBox(width: 4),
                Expanded(child: Text(v.phone, style: Theme.of(context).textTheme.bodySmall)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
