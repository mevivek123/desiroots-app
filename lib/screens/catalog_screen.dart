import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/raipur_roots_api.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final RaipurRootsApi _api = RaipurRootsApi();
  late Future<List<ProductItem>> _productsFuture;

  static const String _defaultBatchId = 'c91f1b32-8e4c-11ef-9a2b-0242ac120002';
  static const String _defaultPassportCode = 'RR-MO-001';

  @override
  void initState() {
    super.initState();
    _productsFuture = _api.fetchProducts();
  }

  void _reloadProducts() {
    setState(() {
      _productsFuture = _api.fetchProducts();
    });
  }

  void _openBatchPassport(String code) {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(RaipurRootsApi.passportUrl(code)));

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text('Batch Passport • $code'),
            backgroundColor: const Color(0xFF1B4332),
            foregroundColor: Colors.white,
          ),
          body: WebViewWidget(controller: controller),
        ),
      ),
    );
  }

  Future<void> _showQuickOrderSheet(ProductItem product) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final clusterCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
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
                      'Order ${product.name}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${product.sellingPrice.toStringAsFixed(0)} / ${product.unitLabel} • ${product.manufacturerName}',
                      style: TextStyle(color: Colors.grey.shade700),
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
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Qty (${product.unitLabel})',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: slot,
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
                        ),
                      ],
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
                                final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;

                                if (name.isEmpty || phone.isEmpty || addr.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please fill name, phone, and address.'),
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

                                  final orderResp = await _api.placeOrder(
                                    customerId: customer['id'].toString(),
                                    deliveryAddress: addr,
                                    productId: product.id,
                                    batchId: _defaultBatchId,
                                    quantity: qty,
                                    deliverySlot: slot,
                                  );

                                  if (!mounted) return;
                                  Navigator.of(ctx).pop();
                                  _reloadProducts();

                                  final orderNo = orderResp['order']?['order_number'] ?? 'Confirmed';
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: const Color(0xFF1B4332),
                                      content: Text('Order placed! Order #: $orderNo (COD)'),
                                    ),
                                  );
                                } catch (e) {
                                  setSheetState(() => submitting = false);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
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
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F2),
      appBar: AppBar(
        title: const Text('DesiRoots'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Scan / View Sample Passport',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.pushNamed(context, '/verify'),
          ),
          IconButton(
            tooltip: 'Refresh Catalog',
            icon: const Icon(Icons.refresh),
            onPressed: _reloadProducts,
          ),
        ],
      ),
      body: FutureBuilder<List<ProductItem>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not connect to Raipur Roots API:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reloadProducts,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('No active batches available right now.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _reloadProducts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                final inStock = item.availableStock > 0;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD8F3DC),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1B4332),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              inStock
                                  ? 'Stock: ${item.availableStock.toStringAsFixed(0)} ${item.unitLabel}'
                                  : 'Out of Stock',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: inStock ? Colors.green.shade800 : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Maker: ${item.manufacturerName} (${item.city})',
                          style: TextStyle(color: Colors.grey.shade800),
                        ),
                        if (item.fssaiLicenseNo.isNotEmpty)
                          Text(
                            'FSSAI: ${item.fssaiLicenseNo}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              '₹${item.sellingPrice.toStringAsFixed(0)} / ${item.unitLabel}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B4332),
                              ),
                            ),
                            const Spacer(),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.pushNamed(context, '/verify'),
                              icon: const Icon(Icons.verified_outlined, size: 18),
                              label: const Text('Passport'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B4332),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: inStock ? () => _showQuickOrderSheet(item) : null,
                              child: const Text('Order'),
                            ),
                          ],
                        ),
                      ],
                    ),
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

