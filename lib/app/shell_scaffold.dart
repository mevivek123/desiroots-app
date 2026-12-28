import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/batch_passport.dart';
import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/order_tracking_screen.dart';
import '../screens/passport_lookup_screen.dart';
import '../services/batch_passport_service.dart';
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
  static const Color _badgeBg = Color(0xFFE6F4EA);

  final CartController _cart = CartController();
  final BatchPassportService _passportService = BatchPassportService();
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
      final uri =
          Uri.parse('https://api.savirm.com/api/v1/orders?phone=$digits');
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
      if (res.statusCode >= 200 &&
          res.statusCode < 300 &&
          decoded is Map<String, dynamic>) {
        final list = (decoded['orders'] as List<dynamic>?) ?? const [];
        if (!mounted) return;
        setState(() {
          _orders = list;
          if (list.isNotEmpty && list.first is Map<String, dynamic>) {
            final latestNum =
                (list.first as Map<String, dynamic>)['order_number']?.toString();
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
    if (raw == 'EVENING_BATCH') return 'Evening Batch Slot';
    if (raw.isEmpty) return 'Standard Delivery Slot';
    return raw.replaceAll('_', ' ');
  }

  String _formatStatus(String raw) {
    final upper = raw.toUpperCase();
    if (upper == 'PLACED' || upper.isEmpty) return 'Order Placed';
    return upper.replaceAll('_', ' ');
  }

  String? _formatAmount(dynamic raw) {
    if (raw == null) return null;
    final parsed = double.tryParse(raw.toString());
    if (parsed == null) return raw.toString();
    return parsed == parsed.roundToDouble()
        ? '₹${parsed.toStringAsFixed(0)}'
        : '₹${parsed.toStringAsFixed(2)}';
  }

  void _openTracking(String code) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OrderTrackingScreen(
          orderCode: code,
          service: _passportService,
          initialDelivery: null as DeliveryTracking?,
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Orders',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Text(
              'Raipur Roots · Live Status & History',
              style: TextStyle(fontSize: 11, color: Color(0xFFD8E6DF)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Orders',
            onPressed: _loadingOrders ? null : _fetchOrdersByPhone,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _lastOrderNumber == null
                            ? 'No recent checkout yet'
                            : 'Latest Order #$_lastOrderNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _lastOrderNumber == null
                            ? 'Add items in Shop and checkout with COD.'
                            : 'Cash on Delivery · Fetch by phone for live updates.',
                        style: const TextStyle(
                          color: Color(0xFFD8F3DC),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _surfaceCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Track Orders by Mobile',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Enter your 10-digit Raipur delivery number.',
                  style: TextStyle(fontSize: 12, color: _textMuted),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        onSubmitted: (_) => _fetchOrdersByPhone(),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: '10-digit mobile number',
                          prefixIcon: const Icon(
                            Icons.phone_android_rounded,
                            size: 18,
                            color: _forestGreen,
                          ),
                          filled: true,
                          fillColor: _surfaceBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: _forestGreen,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _forestGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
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
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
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
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade900,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_orders.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 8),
              child: Text(
                'PAST & ACTIVE ORDERS (${_orders.length})',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: _textMuted,
                ),
              ),
            ),
            ..._orders.map((raw) {
              final row =
                  raw is Map<String, dynamic> ? raw : <String, dynamic>{};
              return _buildOrderCard(row);
            }),
          ] else if (_hasSearchedOrders &&
              !_loadingOrders &&
              _ordersError == null)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: _surfaceCardDecoration(),
              child: Column(
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 36,
                    color: _textMuted,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No orders found for this number',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Verify the 10-digit mobile number or place a new COD order from Shop.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: _textMuted),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _forestGreen,
                      side: const BorderSide(color: _borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => setState(() => _selectedIndex = 0),
                    child: const Text('Browse Shop'),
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
    final status = (order['order_status'] ?? 'PLACED').toString().toUpperCase();
    final payMethod = (order['payment_method'] ?? 'COD').toString();
    final payStatus = (order['payment_status'] ?? 'PENDING').toString();
    final slot = (order['delivery_slot'] ?? '').toString();
    final totalText = _formatAmount(order['total_amount']);
    final batchCode = order['batch_code']?.toString();

    final isPacked = status == 'PACKED' ||
        status == 'OUT_FOR_DELIVERY' ||
        status == 'DELIVERED';
    final isDispatched =
        status == 'OUT_FOR_DELIVERY' || status == 'DELIVERED';
    final isDelivered = status == 'DELIVERED';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: _surfaceCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #$orderNumber',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ),
              if (totalText != null)
                Text(
                  totalText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _forestGreen,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                decoration: BoxDecoration(
                  color: _badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatStatus(status),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _forestGreen,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$payMethod · $payStatus',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8D6E00),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: _borderColor),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: _forestGreen),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatSlot(slot),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                ),
              ),
              if (batchCode != null && batchCode.isNotEmpty)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: _forestGreen,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _openTracking(batchCode),
                  icon: const Icon(Icons.map_outlined, size: 16),
                  label: const Text(
                    'Track',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _stepDot('Placed', true),
              Expanded(child: _stepLine(isPacked)),
              _stepDot('Packed', isPacked),
              Expanded(child: _stepLine(isDispatched)),
              _stepDot('On Way', isDispatched),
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
          active
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: active ? _forestGreen : const Color(0xFFB7C4BC),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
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
