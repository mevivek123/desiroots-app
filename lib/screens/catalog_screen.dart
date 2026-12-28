import 'package:flutter/material.dart';
import '../services/raipur_roots_api.dart';
import '../state/cart_controller.dart';

class CatalogScreen extends StatefulWidget {
  final CartController cart;
  final VoidCallback onOpenCart;

  const CatalogScreen({
    super.key,
    required this.cart,
    required this.onOpenCart,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final RaipurRootsApi _api = RaipurRootsApi();
  final TextEditingController _searchCtrl = TextEditingController();
  late Future<List<ProductItem>> _productsFuture;
  String _selectedCategory = 'ALL';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _productsFuture = _api.fetchProducts();
    _searchCtrl.addListener(() {
      setState(() => _query = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reloadProducts() {
    setState(() {
      _productsFuture = _api.fetchProducts();
    });
  }

  void _addToCart(ProductItem item) {
    widget.cart.addItem(item);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1B4332),
        content: Text('Added ${item.name} to cart'),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
          onPressed: widget.onOpenCart,
        ),
      ),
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

          final allProducts = snapshot.data ?? [];
          if (allProducts.isEmpty) {
            return const Center(child: Text('No active batches available right now.'));
          }

          final categories = <String>{
            'ALL',
            ...allProducts.map((p) => p.category).where((c) => c.isNotEmpty),
          }.toList();

          final filtered = allProducts.where((p) {
            final matchesCat =
                _selectedCategory == 'ALL' || p.category == _selectedCategory;
            final matchesQuery = _query.isEmpty ||
                p.name.toLowerCase().contains(_query) ||
                p.manufacturerName.toLowerCase().contains(_query) ||
                p.city.toLowerCase().contains(_query);
            return matchesCat && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search oils, makers, or Raipur batches...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _reloadProducts(),
                  child: filtered.isEmpty
                      ? const Center(child: Text('No matching products found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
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
                                            color: inStock
                                                ? Colors.green.shade800
                                                : Colors.red,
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
                                          onPressed: () =>
                                              Navigator.pushNamed(context, '/verify'),
                                          icon: const Icon(
                                            Icons.verified_outlined,
                                            size: 18,
                                          ),
                                          label: const Text('Passport'),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF1B4332),
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed:
                                              inStock ? () => _addToCart(item) : null,
                                          child: const Text('Add to Cart'),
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
              ),
            ],
          );
        },
      ),
    );
  }
}