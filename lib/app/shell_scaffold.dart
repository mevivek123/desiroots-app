import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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
  final TextEditingController _phoneCtrl = TextEditingController();
  int _selectedIndex = 0;
  String? _lastOrderNumber;
  List<dynamic> _orders = const [];
  bool _loadingOrders = false;
  String? _ordersError;

  @override
  void dispose() {
    _phoneCtrl.dispose();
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

  Future<void> _fetchOrdersByPhone() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 10) {
      setState(() => _ordersError = 'Enter a valid 10-digit mobile number.');
      return;
    }

    setState(() {
      _loadingOrders = true;
      _ordersError = null;
    });

    try {
      final uri = Uri.parse('https://api.savirm.com/api/v1/orders?phone=$digits');
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300 && decoded is Map<String, dynamic>) {
        final list = (decoded['orders'] as List<dynamic>?) ?? const [];
        if (!mounted) return;
        setState(() {
          _orders = list;
          if (list.isNotEmpty && list.first is Map<String, dynamic>) {
            final latestNum = (list.first as Map<String, dynamic>)['order_number']?.toString();
            if (latestNum != null && latestNum.isNotEmpty) {
              _lastOrderNumber = latestNum;
            }
          }
        });
      } else {
        if (!mounted) return;
        setState(() => _ordersError = 'Could not load orders (HTTP ${res.statusCode}).');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _ordersError = 'Failed to load orders: $e');
    } finally {
      if (mounted) setState(() => _loadingOrders = false);
    }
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
        onOrderPlaced: _onOrderPlaced,
      ),
      Scaffold(
        backgroundColor: const Color(0xFFF6F7F2),
        appBar: AppBar(
          title: const Text('Orders'),
          backgroundColor: const Color(0xFF1B4332),
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 16),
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
                      'Fetch Orders by Mobile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: '10-digit mobile number',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B4332),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _loadingOrders ? null : _fetchOrdersByPhone,
                          child: _loadingOrders
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Fetch'),
                        ),
                      ],
                    ),
                    if (_ordersError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _ordersError!,
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ..._orders.map((raw) {
              final row = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
              final numStr = row['order_number']?.toString() ?? 'Order';
              final status = row['order_status']?.toString() ?? 'PLACED';
              final payMethod = row['payment_method']?.toString() ?? 'COD';
              final payStatus = row['payment_status']?.toString() ?? 'PENDING';
              final slot = row['delivery_slot']?.toString() ?? '';
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  title: Text(
                    'Order #$numStr',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$status • $payMethod ($payStatus)${slot.isEmpty ? '' : ' • $slot'}'),
                ),
              );
            }),
          ],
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