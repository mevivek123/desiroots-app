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
  static const Color _accentGreen = Color(0xFF2D6A4F);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);
  static const Color _badgeBg = Color(0xFFE6F4EA);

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

  int _qtyInCart(ProductItem item) {
    for (final entry in widget.cart.items) {
      if (entry.product.id == item.id) return entry.quantity;
    }
    return 0;
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: _forestGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(message),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: const Color(0xFFD8F3DC),
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            widget.onOpenCart();
          },
        ),
      ),
    );
  }

  void _addOrIncrement(ProductItem item) {
    final currentQty = _qtyInCart(item);
    final minQty = item.minOrderQty < 1 ? 1 : item.minOrderQty;
    final maxQty = item.maxOrderQty < minQty ? minQty : item.maxOrderQty;

    if (currentQty >= maxQty) {
      _showToast('Max $maxQty ${item.unitLabel} allowed per order');
      return;
    }

    if (currentQty == 0) {
      // Add up to minQty on first tap so staples like atta meet the cap immediately.
      for (var i = 0; i < minQty; i++) {
        widget.cart.addItem(item);
      }
      _showToast(
        minQty > 1
            ? 'Added $minQty × ${item.name} (Min order)'
            : 'Added ${item.name} to cart',
      );
      return;
    }

    widget.cart.addItem(item);
    _showToast('Added ${item.name} to cart');
  }

  void _decrementOrRemove(ProductItem item) {
    final currentQty = _qtyInCart(item);
    final minQty = item.minOrderQty < 1 ? 1 : item.minOrderQty;

    if (currentQty <= minQty) {
      widget.cart.remove(item.id);
      return;
    }
    widget.cart.decrement(item.id);
  }

  String _formatCategoryLabel(String raw) {
    if (raw == 'ALL') return 'All';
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
    if (upper.contains('OIL')) return Icons.water_drop_rounded;
    if (upper.contains('GRAIN') || upper.contains('RICE') || upper.contains('FLOUR')) {
      return Icons.grass_rounded;
    }
    if (upper.contains('SPICE')) return Icons.spa_rounded;
    return Icons.eco_rounded;
  }

  Widget _buildOfferStrip() {
    final offers = [
      (
        'FREE DELIVERY',
        'On orders above ₹499',
        Icons.local_shipping_outlined,
      ),
      (
        'BATCH VERIFIED',
        'Lab & FSSAI passport',
        Icons.verified_outlined,
      ),
      (
        'PAY ON DELIVERY',
        'Morning & Evening slots',
        Icons.payments_outlined,
      ),
    ];

    return SizedBox(
      height: 66,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: offers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final (title, subtitle, icon) = offers[idx];
          return Container(
            width: 182,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: _forestGreen),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _forestGreen,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepperOrAdd(ProductItem item) {
    final qty = _qtyInCart(item);
    final maxQty = item.maxOrderQty < 1 ? 10 : item.maxOrderQty;
    final atMax = qty >= maxQty;

    if (qty == 0) {
      return SizedBox(
        width: 104,
        height: 36,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            elevation: 3,
            shadowColor: _forestGreen.withValues(alpha: 0.2),
            backgroundColor: Colors.white,
            foregroundColor: _forestGreen,
            side: const BorderSide(color: _forestGreen, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.zero,
          ),
          onPressed: () => _addOrIncrement(item),
          child: const Text(
            'ADD',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 0.6,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 104,
      height: 36,
      decoration: BoxDecoration(
        color: _forestGreen,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
            ),
            onTap: () => _decrementOrRemove(item),
            child: const SizedBox(
              width: 34,
              height: 36,
              child: Icon(Icons.remove, color: Colors.white, size: 16),
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(10),
            ),
            onTap: atMax ? null : () => _addOrIncrement(item),
            child: SizedBox(
              width: 34,
              height: 36,
              child: Icon(
                Icons.add,
                color: atMax ? Colors.white54 : Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTile(ProductItem item) {
    final minQty = item.minOrderQty < 1 ? 1 : item.minOrderQty;
    final maxQty = item.maxOrderQty < minQty ? minQty : item.maxOrderQty;
    final capLabel = minQty > 1
        ? '· Min $minQty · Max $maxQty'
        : '· Made to order (Max $maxQty)';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: _badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 12,
                            color: _forestGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatCategoryLabel(item.category).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        capLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.sellingPrice.toStringAsFixed(0)} · per ${item.unitLabel}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _forestGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.manufacturerName} · ${item.city}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _textMuted),
                ),
                if (item.fssaiLicenseNo.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      Navigator.pushNamed(context, '/verify');
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 15,
                          color: _accentGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'FSSAI ${item.fssaiLicenseNo} · Passport',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _accentGreen,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 118,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      height: 104,
                      width: 118,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE6F4EA), Color(0xFFD8E6DF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _categoryIcon(item.category),
                            size: 32,
                            color: _forestGreen,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.unitLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: _buildStepperOrAdd(item),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCartBar() {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final count = widget.cart.totalItemCount;
        if (count == 0) return const SizedBox.shrink();

        final remainingForFree = 499 - widget.cart.subtotal;
        final subtitle = remainingForFree > 0
            ? 'Add ₹${remainingForFree.toStringAsFixed(0)} for free delivery'
            : 'Free delivery unlocked';

        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: _forestGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _forestGreen.withValues(alpha: 0.30),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count ${count == 1 ? 'ITEM' : 'ITEMS'} · ₹${widget.cart.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFD8F3DC),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _forestGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    widget.onOpenCart();
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Cart',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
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
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.location_on_rounded, size: 20, color: Color(0xFFD8F3DC)),
            SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Raipur',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                    ],
                  ),
                  Text(
                    'DesiRoots · Farm-Direct Batches',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Color(0xFFD8E6DF)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Batch Passport',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              Navigator.pushNamed(context, '/verify');
            },
          ),
          IconButton(
            tooltip: 'Refresh Catalog',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reloadProducts,
          ),
        ],
      ),
      bottomNavigationBar: _buildFloatingCartBar(),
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
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 36,
                        color: _textMuted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Could not connect to Raipur Roots API:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: _textDark),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _forestGreen,
                        ),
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
            return const Center(
              child: Text('No active batches available right now.'),
            );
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
                  Container(
                    color: _forestGreen,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search cold-pressed oils, makers, batches...',
                        hintStyle: const TextStyle(
                          fontSize: 13.5,
                          color: _textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: _forestGreen,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => _searchCtrl.clear(),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildOfferStrip(),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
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
                          checkmarkColor: Colors.white,
                          selectedColor: _forestGreen,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : _textDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          side: BorderSide(
                            color: selected ? _forestGreen : _borderColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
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
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) =>
                                  _buildProductTile(filtered[index]),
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
