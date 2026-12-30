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

  static const List<String> _defaultCategories = [
    'ALL',
    'SHUDDH_RAS',
    'ANN_DAL',
    'SPICES_PANTRY',
    'CITY_CRAFT',
  ];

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

  String _canonicalCategory(String raw) {
    final upper = raw.trim().toUpperCase();
    if (upper.isEmpty) return 'CITY_CRAFT';
    if (upper == 'SHUDDH_RAS' ||
        upper == 'OILS_GHEE_HONEY' ||
        upper == 'COLD_PRESSED_OILS' ||
        upper.contains('OIL') ||
        upper.contains('GHEE') ||
        upper.contains('HONEY')) {
      return 'SHUDDH_RAS';
    }
    if (upper == 'ANN_DAL' ||
        upper == 'SATTU_GRAINS' ||
        upper == 'ANAAJ_SATTU' ||
        upper.contains('SATTU') ||
        upper.contains('GRAIN') ||
        upper.contains('RICE') ||
        upper.contains('FLOUR') ||
        upper.contains('DAL') ||
        upper.contains('MILLET') ||
        upper.contains('PULSES')) {
      return 'ANN_DAL';
    }
    if (upper == 'SPICES_PANTRY' ||
        upper.contains('SPICE') ||
        upper.contains('PICKLE') ||
        upper.contains('PAPAD') ||
        upper.contains('PANTRY')) {
      return 'SPICES_PANTRY';
    }
    if (upper == 'CITY_CRAFT' ||
        upper.contains('CRAFT') ||
        upper.contains('MURTI') ||
        upper.contains('PATTAL') ||
        upper.contains('DONA') ||
        upper.contains('POTTERY') ||
        upper.contains('BAMBOO') ||
        upper.contains('HANDLOOM')) {
      return 'CITY_CRAFT';
    }
    return raw.trim();
  }

  String _formatCategoryLabel(String raw) {
    switch (_canonicalCategory(raw)) {
      case 'ALL':
        return 'All';
      case 'SHUDDH_RAS':
        return 'Shuddh Ras';
      case 'ANN_DAL':
        return 'Ann & Dal';
      case 'SPICES_PANTRY':
        return 'Spices & Pantry';
      case 'CITY_CRAFT':
        return 'City Craft';
      default:
        return raw
            .replaceAll('_', ' ')
            .toLowerCase()
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
    }
  }

  IconData _categoryIcon(String raw) {
    switch (_canonicalCategory(raw)) {
      case 'SHUDDH_RAS':
        return Icons.water_drop_rounded;
      case 'ANN_DAL':
        return Icons.grass_rounded;
      case 'SPICES_PANTRY':
        return Icons.spa_rounded;
      case 'CITY_CRAFT':
        return Icons.palette_rounded;
      default:
        return Icons.storefront_rounded;
    }
  }

  bool _matchesCategory(ProductItem item, String selected) {
    if (selected == 'ALL') return true;
    return _canonicalCategory(item.category) == _canonicalCategory(selected);
  }

  bool _matchesSearch(ProductItem item, String query) {
    if (query.isEmpty) return true;
    final catLabel = _formatCategoryLabel(item.category).toLowerCase();
    return item.name.toLowerCase().contains(query) ||
        item.manufacturerName.toLowerCase().contains(query) ||
        item.city.toLowerCase().contains(query) ||
        item.category.toLowerCase().contains(query) ||
        catLabel.contains(query);
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      itemCount: 4,
      itemBuilder: (_, _) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 82,
                      height: 18,
                      decoration: BoxDecoration(
                        color: _badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF0EB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF0EB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 96,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 118,
                height: 104,
                decoration: BoxDecoration(
                  color: const Color(0xFFECF0EB),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOfferStrip() {
    final offers = [
      (
        'FREE DELIVERY',
        'On orders above ₹499',
        Icons.local_shipping_outlined,
      ),
      (
        'VERIFIED MAKERS',
        'Local craft & FSSAI batches',
        Icons.verified_outlined,
      ),
      (
        'PAY ON DELIVERY',
        'Morning & Evening slots',
        Icons.payments_outlined,
      ),
    ];

    return SizedBox(
      height: 64,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: offers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final (title, subtitle, icon) = offers[idx];
          return Container(
            width: 186,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderColor),
              boxShadow: [
                BoxShadow(
                  color: _forestGreen.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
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
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: _forestGreen,
                          letterSpacing: 0.35,
                        ),
                      ),
                      const SizedBox(height: 1),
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

  Widget _buildFallbackThumb(ProductItem item) {
    return Container(
      height: 104,
      width: 118,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6F4EA), Color(0xFFD4E8DC)],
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
    );
  }

  Widget _buildProductThumbnail(ProductItem item) {
    final url = item.imageUrl?.trim() ?? '';
    if (url.isEmpty) {
      return _buildFallbackThumb(item);
    }

    return Container(
      height: 104,
      width: 118,
      decoration: BoxDecoration(
        color: _badgeBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              url,
              fit: BoxFit.cover,
              cacheWidth: 354,
              cacheHeight: 312,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return _buildFallbackThumb(item);
              },
              errorBuilder: (_, _, _) => _buildFallbackThumb(item),
            ),
            Positioned(
              left: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.unitLabel,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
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
            elevation: 2,
            shadowColor: _forestGreen.withValues(alpha: 0.18),
            backgroundColor: Colors.white,
            foregroundColor: _forestGreen,
            side: const BorderSide(color: _forestGreen, width: 1.25),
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
        ? 'Min $minQty · Max $maxQty'
        : 'Max $maxQty per order';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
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
                          Icon(
                            _categoryIcon(item.category),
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
                    Text(
                      capLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₹${item.sellingPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: _forestGreen,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '/ ${item.unitLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.manufacturerName} · ${item.city}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _textMuted),
                ),
                if (item.fssaiLicenseNo.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      Navigator.pushNamed(context, '/verify');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _surfaceBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.qr_code_2_rounded,
                            size: 14,
                            color: _accentGreen,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'FSSAI ${item.fssaiLicenseNo} · Passport',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: _accentGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 118,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildProductThumbnail(item),
                ),
                Positioned(
                  bottom: 0,
                  child: _buildStepperOrAdd(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoMatchesCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: _badgeBg,
              child: Icon(
                Icons.search_off_rounded,
                size: 26,
                color: _forestGreen,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No matching batches found',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try a different search term or reset your category filter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: _textMuted),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _forestGreen,
                side: const BorderSide(color: _forestGreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                _searchCtrl.clear();
                setState(() {
                  _selectedCategory = 'ALL';
                  _query = '';
                });
              },
              child: const Text(
                'Clear Filters',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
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
                    'Raipur Roots · Local Makers & Goods',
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
            return _buildLoadingSkeleton();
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

          final extraCategories = <String>{
            for (final p in allProducts)
              if (p.category.trim().isNotEmpty &&
                  !_defaultCategories.contains(_canonicalCategory(p.category)))
                p.category.trim(),
          }.toList();

          final categories = [..._defaultCategories, ...extraCategories];

          final filtered = allProducts
              .where((p) => _matchesCategory(p, _selectedCategory) && _matchesSearch(p, _query))
              .toList();

          return ListenableBuilder(
            listenable: widget.cart,
            builder: (context, _) {
              return Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: _forestGreen,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(18),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search oils, honey, sattu, pattal, murti...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: _forestGreen,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: _textMuted,
                                ),
                                onPressed: () => _searchCtrl.clear(),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildOfferStrip(),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final cat = categories[idx];
                        final selected = _selectedCategory == cat;
                        return ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          backgroundColor: Colors.white,
                          selectedColor: _forestGreen,
                          side: BorderSide(
                            color: selected ? _forestGreen : _borderColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          avatar: Icon(
                            _categoryIcon(cat),
                            size: 16,
                            color: selected ? Colors.white : _forestGreen,
                          ),
                          label: Text(
                            _formatCategoryLabel(cat),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : _textDark,
                            ),
                          ),
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Text(
                          '${filtered.length} ${filtered.length == 1 ? 'item' : 'items'} available',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _textMuted,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedCategory != 'ALL' || _query.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _selectedCategory = 'ALL';
                                _query = '';
                              });
                            },
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _forestGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? _buildNoMatchesCard()
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => _buildProductTile(filtered[i]),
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
