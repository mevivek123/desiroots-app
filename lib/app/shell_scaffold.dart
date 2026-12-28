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
  static const Color _forestGreen = Color(0xFF1B4332);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);

  final CartController _cart = CartController();
  final TextEditingController _phoneCtrl = TextEditingController();
  int _selectedIndex = 0;
  String? _lastOrderNumber;
  List<dynamic> _orders = const [];
  bool _loadingOrders = false;
  bool _hasSearchedOrders = false;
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
      setState(() {
        _hasSearchedOrders = true;
        _ordersError = 'Enter a valid 10-digit mobile number.';
      });
      return;
    }

    setState(() {
      _loadingOrders = true;
      _hasSearchedOrders = true;
      _ordersError = null;
    });

    try {
      final uri = Uri.parse('https://api.savirm.com/api/v1/orders?phone=$digits');
      final res = await http.get(uri).timeout(const Duration(seconds: 20));

      final trimmed = res.body.trimLeft();
      if (trimmed.startsWith('<')) {
        if (!mounted) return;
        setState(() {
          _orders = const [];
          _ordersError = 'Orders API returned HTML (HTTP ${res.statusCode}).';
        });
        return;
      }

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
        setState(() {
          _orders = const [];
          _ordersError = 'Could not load orders (HTTP ${res.statusCode}).';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _orders = const [];
        _ordersError = 'Failed to load orders: $e';
      });
    } finally {
      if (mounted) setState(() => _loadingOrders = false);
    }
  }

  BoxDecoration _surfaceCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: _forestGreen.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  String _formatSlot(String raw) {
    if (raw == 'MORNING_FRESH') return 'Morning Fresh Slot (6–9 AM)';
    if (raw.isEmpty) return 'Standard Delivery Slot';
    return raw.replaceAll('_', ' ');
  }

  String _formatStatus(String raw) {
    if (raw == 'PLACED') return 'Order Placed';
    if (raw.isEmpty) return 'Order Placed';
    return raw.replaceAll('_', ' ');
  }

  String? _formatAmount(dynamic raw) {
    if (raw == null) return null;
    final parsed = double.tryParse(raw.toString());
    if (parsed == null) return raw.toString();
    return parsed == parsed.roundToDouble()
        ? '₹${parsed.toStringAsFixed(0)}'
        : '₹${parsed.toStringAsFixed(2)}';
  }

  Widget _buildOrdersTab() {
    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Orders',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            Text(
              'Raipur Roots · Farm Direct',
              style: TextStyle(fontSize: 11, color: Color(0xFFD8E6DF)),
            ),
          ],
        ),
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _surfaceCardDecoration(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4EA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.verified_user_outlined, color: _forestGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Order Status',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _lastOrderNumber == null
                            ? 'No recent checkout in this session yet. Add items in Shop and checkout from Cart.'
                            : 'Order #$_lastOrderNumber placed with Cash on Delivery.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _surfaceCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fetch Orders by Mobile',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Look up active and past orders linked to your Raipur delivery number.',
                  style: TextStyle(fontSize: 12, color: _textMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: '10-digit mobile number',
                          prefixIcon: const Icon(Icons.phone_android_rounded, size: 18),
                          filled: true,
                          fillColor: _surfaceBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: _forestGreen, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _forestGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                          : const Text(
                              'Fetch',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ],
                ),
                if (_ordersError != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _ordersError!,
                      style: TextStyle(fontSize: 12, color: Colors.red.shade900),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_orders.isNotEmpty)
            ..._orders.map((raw) {
              final row = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
              return _buildOrderCard(row);
            })
          else if (_hasSearchedOrders && !_loadingOrders && _ordersError == null)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: _surfaceCardDecoration(),
              child: const Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 36, color: _textMuted),
                  SizedBox(height: 8),
                  Text(
                    'No orders found for this number',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Verify the 10-digit mobile number or place a new COD order from Shop.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: _textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderNumber = order['order_number']?.toString() ?? 'Order';
    final status = (order['order_status'] ?? 'PLACED').toString();
    final payMethod = (order['payment_method'] ?? 'COD').toString();
    final payStatus = (order['payment_status'] ?? 'PENDING').toString();
    final slot = (order['delivery_slot'] ?? '').toString();
    final totalText = _formatAmount(order['total_amount']);

    final isPlaced = status == 'PLACED';
    final isPacked = status == 'PACKED' || status == 'OUT_FOR_DELIVERY' || status == 'DELIVERED';
    final isDelivered = status == 'DELIVERED';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _surfaceCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #$orderNumber',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              if (totalText != null)
                Text(
                  totalText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _forestGreen,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPlaced ? const Color(0xFFE6F4EA) : const Color(0xFFEEF2F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatStatus(status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPlaced ? _forestGreen : _textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$payMethod · $payStatus',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF8D6E00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: _forestGreen),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatSlot(slot),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stepDot('Placed', true),
              Expanded(child: _stepLine(isPacked)),
              _stepDot('Packed', isPacked),
              Expanded(child: _stepLine(isDelivered)),
              _stepDot('Delivered', isDelivered),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepDot(String label, bool active) {
    return Column(
      children: [
        Icon(
          active ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: active ? _forestGreen : const Color(0xFFB7C4BC),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? _forestGreen : _textMuted,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(bool active) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      color: active ? _forestGreen : const Color(0xFFD5DED8),
    );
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
      _buildOrdersTab(),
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
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFD8E9DF),
            onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront, color: _forestGreen),
                label: 'Shop',
              ),
              const NavigationDestination(
                icon: Icon(Icons.verified_outlined),
                selectedIcon: Icon(Icons.verified, color: _forestGreen),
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
                  child: const Icon(Icons.shopping_bag, color: _forestGreen),
                ),
                label: 'Cart',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: _forestGreen),
                label: 'Orders',
              ),
            ],
          ),
        );
      },
    );
  }
}
