import 'package:flutter/material.dart';
import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/passport_lookup_screen.dart';
import '../state/cart_controller.dart';

class ShellScaffold extends StatefulWidget {
  const ShellScaffold({super.key});

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> {
  final CartController _cart = CartController();
  int _selectedIndex = 0;
  String? _lastOrderNumber;

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  void _openCartTab() {
    setState(() => _selectedIndex = 2);
  }

  void _onOrderPlaced(String? orderNumber) {
    setState(() {
      if (orderNumber != null && orderNumber.isNotEmpty) {
        _lastOrderNumber = orderNumber;
      }
      _selectedIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CatalogScreen(
        cart: _cart,
        onOpenCart: _openCartTab,
      ),
      const PassportLookupScreen(),
      CartScreen(
        cart: _cart,
        onOrderPlaced: () => _onOrderPlaced(null),
      ),
      Scaffold(
        backgroundColor: const Color(0xFFF6F7F2),
        appBar: AppBar(
          title: const Text('Orders'),
          backgroundColor: const Color(0xFF1B4332),
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Order Status',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _lastOrderNumber == null
                            ? 'No recent checkout in this session yet. Add items in Shop and checkout from Cart.'
                            : 'Order #$_lastOrderNumber placed (COD).',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        final count = _cart.totalItemCount;
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Shop',
              ),
              const NavigationDestination(
                icon: Icon(Icons.verified_outlined),
                selectedIcon: Icon(Icons.verified),
                label: 'Passport',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag),
                ),
                label: 'Cart',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
            ],
          ),
        );
      },
    );
  }
}