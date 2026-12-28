import 'package:flutter/material.dart';
import '../services/raipur_roots_api.dart';
import '../state/cart_controller.dart';

class CartScreen extends StatefulWidget {
  final CartController cart;
  final void Function(String? orderNumber) onOrderPlaced;

  const CartScreen({
    super.key,
    required this.cart,
    required this.onOrderPlaced,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color _forestGreen = Color(0xFF1B4332);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);

  final RaipurRootsApi _api = RaipurRootsApi();

  BoxDecoration _cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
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

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, color: _textMuted, size: 20),
      filled: true,
      fillColor: _surfaceBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _forestGreen, width: 1.5),
      ),
    );
  }

  Future<void> _openCheckoutSheet() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final clusterCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    String slot = 'MORNING_FRESH';
    bool submitting = false;
    String? errorText;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4EA),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_shipping_outlined,
                            color: _forestGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Cash on Delivery Checkout',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: _textDark,
                                ),
                              ),
                              Text(
                                'Total payable: ₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameCtrl,
                      decoration: _fieldDecoration(
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: _fieldDecoration(
                        label: 'Mobile Number (10 digits)',
                        icon: Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: clusterCtrl,
                      decoration: _fieldDecoration(
                        label: 'Colony / Apartment Cluster',
                        hint: 'e.g., Shankar Nagar',
                        icon: Icons.apartment_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addressCtrl,
                      maxLines: 2,
                      decoration: _fieldDecoration(
                        label: 'Flat / House No. & Full Delivery Address',
                        icon: Icons.location_on_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Delivery Slot',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Morning Fresh')),
                            selected: slot == 'MORNING_FRESH',
                            selectedColor: _forestGreen,
                            backgroundColor: _surfaceBg,
                            labelStyle: TextStyle(
                              color: slot == 'MORNING_FRESH'
                                  ? Colors.white
                                  : _textDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                            side: BorderSide(
                              color: slot == 'MORNING_FRESH'
                                  ? _forestGreen
                                  : _borderColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (_) =>
                                setSheetState(() => slot = 'MORNING_FRESH'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Evening Batch')),
                            selected: slot == 'EVENING_BATCH',
                            selectedColor: _forestGreen,
                            backgroundColor: _surfaceBg,
                            labelStyle: TextStyle(
                              color: slot == 'EVENING_BATCH'
                                  ? Colors.white
                                  : _textDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                            side: BorderSide(
                              color: slot == 'EVENING_BATCH'
                                  ? _forestGreen
                                  : _borderColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (_) =>
                                setSheetState(() => slot = 'EVENING_BATCH'),
                          ),
                        ),
                      ],
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          errorText!,
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _forestGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: submitting
                            ? null
                            : () async {
                                debugPrint('COD_TAP: starting checkout');
                                FocusScope.of(ctx).unfocus();
                                final name = nameCtrl.text.trim();
                                final phone = phoneCtrl.text.trim();
                                final addr = addressCtrl.text.trim();
                                final digitsOnly =
                                    phone.replaceAll(RegExp(r'[^0-9]'), '');

                                if (name.isEmpty ||
                                    digitsOnly.length != 10 ||
                                    addr.isEmpty) {
                                  setSheetState(() {
                                    errorText =
                                        'Enter full name, a 10-digit mobile number, and delivery address.';
                                  });
                                  return;
                                }

                                setSheetState(() {
                                  submitting = true;
                                  errorText = null;
                                });

                                try {
                                  final customer = await _api
                                      .registerOrGetCustomer(
                                        fullName: name,
                                        phone: digitsOnly,
                                        deliveryAddress: addr,
                                        clusterOrSociety: clusterCtrl.text.trim(),
                                      )
                                      .timeout(const Duration(seconds: 20));

                                  final orderItems = widget.cart.items
                                      .map((ci) => {
                                            'product_id': ci.product.id,
                                            'batch_id': ci.batchId,
                                            'quantity': ci.quantity,
                                          })
                                      .toList();

                                  final orderResp = await _api
                                      .placeCartOrder(
                                        customerId: customer['id'].toString(),
                                        deliveryAddress: addr,
                                        items: orderItems,
                                        deliverySlot: slot,
                                        deliveryFee: widget.cart.deliveryFee,
                                      )
                                      .timeout(const Duration(seconds: 20));

                                  widget.cart.clear();
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  if (!mounted) return;

                                  final orderNo =
                                      orderResp['order']?['order_number'] ??
                                          'Confirmed';
                                  messenger.showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: _forestGreen,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      content: Text(
                                        'Order placed! Order #: $orderNo (COD)',
                                      ),
                                    ),
                                  );
                                  widget.onOrderPlaced(
                                    orderResp['order']?['order_number']
                                        ?.toString(),
                                  );
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  setSheetState(() {
                                    submitting = false;
                                    errorText = 'Order failed: $e';
                                  });
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Confirm COD Order',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFE6F4EA),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 30,
                  color: _forestGreen,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Add farm-direct Raipur batches from the Shop tab to start an order.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: _textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemCard(CartItem item) {
    final lineTotal = item.product.sellingPrice * item.quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: _forestGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '₹${item.product.sellingPrice.toStringAsFixed(0)} / ${item.product.unitLabel}',
                      style: const TextStyle(fontSize: 12.5, color: _textMuted),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${lineTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                  color: _forestGreen,
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: _borderColor),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => widget.cart.remove(item.product.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Remove', style: TextStyle(fontSize: 12.5)),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: _forestGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.remove,
                        color: Colors.white,
                        size: 16,
                      ),
                      onPressed: () => widget.cart.decrement(item.product.id),
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 16,
                      ),
                      onPressed: () => widget.cart.increment(item.product.id),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final items = widget.cart.items;
        final freeDeliveryRemaining = 499 - widget.cart.subtotal;

        return Scaffold(
          backgroundColor: _surfaceBg,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Cart',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                Text(
                  items.isEmpty
                      ? 'Raipur Roots · Empty'
                      : '${widget.cart.totalItemCount} ${widget.cart.totalItemCount == 1 ? 'item' : 'items'} · COD Available',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFD8E6DF),
                  ),
                ),
              ],
            ),
            backgroundColor: _forestGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Clear Cart',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: widget.cart.clear,
                ),
            ],
          ),
          body: items.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            _buildCartItemCard(items[index]),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                        border: const Border(
                          top: BorderSide(color: _borderColor),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _forestGreen.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (freeDeliveryRemaining > 0)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F4EA),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Add ₹${freeDeliveryRemaining.toStringAsFixed(0)} more for free Raipur delivery',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _forestGreen,
                                  ),
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Subtotal',
                                  style: TextStyle(color: _textMuted),
                                ),
                                Text(
                                  '₹${widget.cart.subtotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Delivery (Free above ₹499)',
                                  style: TextStyle(color: _textMuted),
                                ),
                                Text(
                                  widget.cart.deliveryFee == 0
                                      ? 'FREE'
                                      : '₹${widget.cart.deliveryFee.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: widget.cart.deliveryFee == 0
                                        ? _forestGreen
                                        : _textDark,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18, color: _borderColor),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),
                                Text(
                                  '₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: _forestGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _forestGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _openCheckoutSheet,
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                ),
                                label: const Text(
                                  'Proceed to Checkout',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
