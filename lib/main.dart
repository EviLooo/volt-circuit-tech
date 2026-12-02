// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Add the course API settings using --dart-define-from-file=local.supabase.json, then run again.'),
        )),
      ),
    ));
    return;
  }
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
    ],
    child: const VitrineApp(),
  ));
}

class VitrineApp extends StatelessWidget {
  const VitrineApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Volt Circuit Tech',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      // Rebuilds on every login and logout. Supabase saves the session,
      // so the user stays logged in after closing the app (FR1).
      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (context, _) {
          final user = supabase.auth.currentUser;
          if (user == null) return const LoginScreen();
          return ChangeNotifierProvider(
            key: ValueKey(user.id),
            create: (_) => CartProvider()..load(),
            child: const HomeShell(),
          );
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    // Load this user's favorites once after login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritesProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select((CartProvider cart) => cart.count);
    final orderRevision = context.select((CartProvider cart) => cart.orderRevision);
    return Scaffold(
      body: IndexedStack(index: index, children: [
        const VitrineListScreen(),
        const SearchScreen(),
        const FavoritesScreen(),
        const CartScreen(),
        OrdersScreen(key: ValueKey(orderRevision)),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.storefront), label: 'Vitrine'),
          const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          const NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Favorites'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
        ],
      ),
    );
  }
}
