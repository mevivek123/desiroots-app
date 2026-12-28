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
  static const Color _forestGreen = Color(0xFF1B4332);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);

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
        behavior: SnackBarBehavior.floating,
        backgroundColor: _forestGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text('Added ${item.name} to cart'),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: const Color(0xFFD8F3DC),
          onPressed: widget.onOpenCart,
        ),
      ),
    );
  }

  int _qtyInCart(ProductItem item) {
    for (final entry in widget.cart.items) {
      if (entry.product.id == item.id) return entry.quantity;
    }
    return 0;
  }

  String _formatCategoryLabel(String raw) {
    if (raw == 'ALL') return 'All Batches';
    return raw
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  IconData _categoryIcon(String raw) {
    final upper = raw.toUpperCase();
    if (upper.contains('OIL')) return Icons.water_drop_outlined;
    if (upper.contains('GRAIN') || upper.contains('RICE')) return Icons.grass_outlined;
    if (upper.contains('SPICE')) return Icons.spa_outlined;
    return Icons.eco_outlined;
  }

  BoxDecoration _cardDecoration() {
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

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.verified_user_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Farm-Direct · Batch Verified',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Small-lot Raipur staples with FSSAI & lab passports.',
                  style: TextStyle(
                    color: Color(0xFFD8F3DC),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductItem item) {
    final inStock = item.availableStock > 0;
    final qty = _qtyInCart(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_categoryIcon(item.category), color: _forestGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4EA),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatCategoryLabel(item.category),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _forestGreen,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: inStock
                                ? const Color(0xFFF1F6F3)
                                : const Color(0xFFFDECEC),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            inStock
                                ? '${item.availableStock.toStringAsFixed(0)} ${item.unitLabel} left'
                                : 'Out of Stock',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: inStock ? _textMuted : Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.store_mall_directory_outlined, size: 15, color: _textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${item.manufacturerName} · ${item.city}',
                  style: const TextStyle(fontSize: 12.5, color: _textMuted),
                ),
              ),
            ],
          ),
          if (item.fssaiLicenseNo.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.verified_outlined, size: 14, color: _forestGreen),
                const SizedBox(width: 6),
                Text(
                  'FSSAI ${item.fssaiLicenseNo}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: _forestGreen,
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 20, color: _borderColor),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${item.sellingPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _forestGreen,
                    ),
                  ),
                  Text(
                    'per ${item.unitLabel}',
                    style: const TextStyle(fontSize: 11, color: _textMuted),
                  ),
                ],
              ),
              const Spacer(),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _textDark,
                  side: const BorderSide(color: _borderColor),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pushNamed(context, '/verify'),
                icon: const Icon(Icons.qr_code_2_rounded, size: 17),
                label: const Text('Passport', style: TextStyle(fontSize: 12.5)),
              ),
              const SizedBox(width: 8),
              if (!inStock)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: null,
                  child: const Text('Sold Out'),
                )
              else if (qty == 0)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _addToCart(item),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
                )
              else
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
                        icon: const Icon(Icons.remove, color: Colors.white, size: 16),
                        onPressed: () => widget.cart.decrement(item.id),
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add, color: Colors.white, size: 16),
                        onPressed: () => _addToCart(item),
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

  Widget _buildBottomCartBar() {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final count = widget.cart.totalItemCount;
        if (count == 0) return const SizedBox.shrink();

        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _forestGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _forestGreen.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count ${count == 1 ? 'item' : 'items'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '₹${widget.cart.subtotal.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: widget.onOpenCart,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                  label: const Text('View Cart', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DesiRoots',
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
        actions: [
          IconButton(
            tooltip: 'Scan / View Sample Passport',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => Navigator.pushNamed(context, '/verify'),
          ),
          IconButton(
            tooltip: 'Refresh Catalog',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reloadProducts,
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomCartBar(),
      body: FutureBuilder<List<ProductItem>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _forestGreen),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _cardDecoration(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 36, color: _textMuted),
                      const SizedBox(height: 10),
                      Text(
                        'Could not connect to Raipur Roots API:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: _textDark),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: _forestGreen),
                        onPressed: _reloadProducts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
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

          return ListenableBuilder(
            listenable: widget.cart,
            builder: (context, _) {
              return Column(
                children: [
                  _buildHeroBanner(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search oils, makers, or Raipur batches...',
                        prefixIcon: const Icon(Icons.search_rounded, color: _textMuted),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => _searchCtrl.clear(),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _forestGreen, width: 1.5),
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
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final cat = categories[idx];
                        final selected = cat == _selectedCategory;
                        return ChoiceChip(
                          label: Text(_formatCategoryLabel(cat)),
                          selected: selected,
                          selectedColor: _forestGreen,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : _textDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          side: BorderSide(
                            color: selected ? _forestGreen : _borderColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: RefreshIndicator(
                      color: _forestGreen,
                      onRefresh: () async => _reloadProducts(),
                      child: filtered.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 80),
                                Center(child: Text('No matching products found.')),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) =>
                                  _buildProductCard(filtered[index]),
                            ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
