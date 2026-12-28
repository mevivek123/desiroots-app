import 'package:flutter/material.dart';
import '../services/raipur_roots_api.dart';
import '../state/cart_controller.dart';

class CartScreen extends StatefulWidget {
  final CartController cart;
  final VoidCallback onOrderPlaced;

  const CartScreen({
    super.key,
    required this.cart,
    required this.onOrderPlaced,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final RaipurRootsApi _api = RaipurRootsApi();

  Future<void> _openCheckoutSheet() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final clusterCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    String slot = 'MORNING_FRESH';
    bool submitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checkout ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${widget.cart.grandTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number (10 digits)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: clusterCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Colony / Apartment Cluster (e.g., Shankar Nagar)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addressCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Flat / House No. & Full Delivery Address',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: slot,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Slot',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'MORNING_FRESH',
                          child: Text('Morning Fresh'),
                        ),
                        DropdownMenuItem(
                          value: 'EVENING_BATCH',
                          child: Text('Evening Batch'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheetState(() => slot = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B4332),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: submitting
                            ? null
                            : () async {
                                final name = nameCtrl.text.trim();
                                final phone = phoneCtrl.text.trim();
                                final addr = addressCtrl.text.trim();
final messenger = ScaffoldMessenger.of(context);

                                final digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
if (name.isEmpty || digitsOnly.length != 10 || addr.isEmpty) {
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text('Enter full name, a 10-digit mobile number, and delivery address.'),
                                    ),
                                  );
                                  return;
                                }

                                setSheetState(() => submitting = true);
                                try {
                                  final customer = await _api.registerOrGetCustomer(
                                    fullName: name,
                                    phone: phone,
                                    deliveryAddress: addr,
                                    clusterOrSociety: clusterCtrl.text.trim(),
                                  );

                                  final orderItems = widget.cart.items
                                      .map((ci) => {
                                            'product_id': ci.product.id,
                                            'batch_id': ci.batchId,
                                            'quantity': ci.quantity,
                                          })
                                      .toList();

                                  final orderResp = await _api.placeCartOrder(
                                    customerId: customer['id'].toString(),
                                    deliveryAddress: addr,
                                    items: orderItems,
                                    deliverySlot: slot,
                                    deliveryFee: widget.cart.deliveryFee,
                                  );

                                  widget.cart.clear();
if (ctx.mounted) Navigator.of(ctx).pop();
if (!mounted) return;

                                  final orderNo = orderResp['order']?['order_number'] ?? 'Confirmed';
                                  messenger.showSnackBar(
                                    SnackBar(
                                      backgroundColor: const Color(0xFF1B4332),
                                      content: Text('Order placed! Order #: $orderNo (COD)'),
                                    ),
                                  );
                                  widget.onOrderPlaced();
                                } catch (e) {
                                  setSheetState(() => submitting = false);
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('Error: $e')),
                                  );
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
                            : const Text('Confirm COD Order'),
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final items = widget.cart.items;
        return Scaffold(
          backgroundColor: const Color(0xFFF6F7F2),
          appBar: AppBar(
            title: const Text('Your Cart'),
            backgroundColor: const Color(0xFF1B4332),
            foregroundColor: Colors.white,
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Clear Cart',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.cart.clear,
                ),
            ],
          ),
          body: items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_bag_outlined, size: 56, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'Your cart is empty',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4),
                      Text('Add fresh Raipur products from the Shop tab.'),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${item.product.sellingPrice.toStringAsFixed(0)} / ${item.product.unitLabel}',
                                          style: TextStyle(color: Colors.grey.shade700),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline),
                                        onPressed: () =>
                                            widget.cart.decrement(item.product.id),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline),
                                        onPressed: () =>
                                            widget.cart.increment(item.product.id),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Subtotal'),
                                Text('ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${widget.cart.subtotal.toStringAsFixed(0)}'),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Delivery (Free above ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹499)'),
                                Text(widget.cart.deliveryFee == 0
                                    ? 'FREE'
                                    : 'ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${widget.cart.deliveryFee.toStringAsFixed(0)}'),
                              ],
                            ),
                            const Divider(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${widget.cart.grandTotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B4332),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1B4332),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: _openCheckoutSheet,
                                child: const Text('Proceed to Checkout'),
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