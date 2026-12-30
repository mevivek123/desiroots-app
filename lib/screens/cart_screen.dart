import 'package:flutter/material.dart';
import '../services/raipur_roots_api.dart';
import '../state/cart_controller.dart';
import '../services/places_service.dart';
import '../widgets/raipur_address_field.dart';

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
  static const Color _accentGreen = Color(0xFF2D6A4F);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);
  static const Color _badgeBg = Color(0xFFE6F4EA);

  final RaipurRootsApi _api = RaipurRootsApi();

  BoxDecoration _cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: _forestGreen.withValues(alpha: 0.045),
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
      labelStyle: const TextStyle(fontSize: 13, color: _textMuted),
      prefixIcon:
          icon == null ? null : Icon(icon, color: _forestGreen, size: 20),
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

  Widget _buildItemThumb(ProductItem product) {
    final url = product.imageUrl?.trim() ?? '';
    final fallback = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6F4EA), Color(0xFFD4E8DC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Icon(
        _categoryIcon(product.category),
        color: _forestGreen,
        size: 22,
      ),
    );

    if (url.isEmpty) return fallback;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: _badgeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          cacheWidth: 144,
          cacheHeight: 144,
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }

  Widget _buildSlotOption({
    required String title,
    required String timing,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? _forestGreen : _surfaceBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? _forestGreen : _borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? const Color(0xFFD8F3DC) : _forestGreen,
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : _textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                timing,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? const Color(0xFFD8F3DC) : _textMuted,
                ),
              ),
            ],
          ),
        ),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final itemCount = widget.cart.totalItemCount;
            final isFree = widget.cart.deliveryFee == 0;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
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
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _badgeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_shipping_outlined,
                            color: _forestGreen,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Delivery & Checkout',
                                style: TextStyle(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                ),
                              ),
                              Text(
                                'Pay by cash or UPI on delivery',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          icon: const Icon(Icons.close_rounded, color: _textMuted),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: _badgeBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _forestGreen.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.receipt_long_rounded,
                            size: 16,
                            color: _forestGreen,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$itemCount ${itemCount == 1 ? 'item' : 'items'} · ${isFree ? 'Free Delivery' : '₹${widget.cart.deliveryFee.toStringAsFixed(0)} Delivery'}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _textDark,
                              ),
                            ),
                          ),
                          Text(
                            '₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: _forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: _fieldDecoration(
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: _fieldDecoration(
                        label: 'Mobile Number (10 digits)',
                        icon: Icons.phone_outlined,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: clusterCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: _fieldDecoration(
                        label: 'Colony / Apartment Cluster',
                        hint: 'e.g., Shankar Nagar',
                        icon: Icons.apartment_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RaipurAddressField(
                      addressController: addressCtrl,
                      onAddressSelected: (ResolvedAddress addr) {
                        if (addr.area.isNotEmpty &&
                            clusterCtrl.text.trim().isEmpty) {
                          clusterCtrl.text = addr.area;
                        }
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Preferred Delivery Slot',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildSlotOption(
                          title: 'Morning Fresh',
                          timing: '6:00 – 9:00 AM',
                          icon: Icons.wb_sunny_outlined,
                          selected: slot == 'MORNING_FRESH',
                          onTap: () =>
                              setSheetState(() => slot = 'MORNING_FRESH'),
                        ),
                        const SizedBox(width: 10),
                        _buildSlotOption(
                          title: 'Evening Batch',
                          timing: '5:00 – 8:00 PM',
                          icon: Icons.nights_stay_outlined,
                          selected: slot == 'EVENING_BATCH',
                          onTap: () =>
                              setSheetState(() => slot = 'EVENING_BATCH'),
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: Colors.red.shade800,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                errorText!,
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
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
                                        clusterOrSociety:
                                            clusterCtrl.text.trim(),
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

                                  final orderNumber = orderResp['order']
                                          ?['order_number']
                                      ?.toString();
                                  final orderNo = orderNumber ?? 'Confirmed';

                                  if (ctx.mounted) Navigator.of(ctx).pop();

                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (!mounted) return;
                                    widget.cart.clear();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: _forestGreen,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        content: Text(
                                          'Order placed! Order #: $orderNo (COD)',
                                        ),
                                      ),
                                    );
                                    widget.onOrderPlaced(orderNumber);
                                  });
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
                            : Text(
                                'Confirm COD Order · ₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: _cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: _badgeBg,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 32,
                  color: _forestGreen,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add local Raipur batches from Shop to start a Cash on Delivery order.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _textMuted,
                  height: 1.35,
                ),
              ),
              if (Navigator.of(context).canPop()) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.storefront_rounded, size: 18),
                  label: const Text(
                    'Browse Local Makers',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFreeDeliveryBar(double subtotal) {
    const threshold = 499.0;
    final progress = (subtotal / threshold).clamp(0.0, 1.0);
    final remaining = threshold - subtotal;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: _badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  size: 16,
                  color: _forestGreen,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  remaining > 0
                      ? 'Add ₹${remaining.toStringAsFixed(0)} more for FREE Raipur delivery'
                      : 'Free Raipur delivery unlocked on this order!',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _forestGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: _badgeBg,
              valueColor: const AlwaysStoppedAnimation<Color>(_accentGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemRow(CartItem item) {
    final lineTotal = item.product.sellingPrice * item.quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(radius: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildItemThumb(item.product),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: _textDark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.product.sellingPrice.toStringAsFixed(0)} · ${item.product.unitLabel}',
                  style: const TextStyle(fontSize: 12, color: _textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: _forestGreen,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(9),
                      ),
                      onTap: () => widget.cart.decrement(item.product.id),
                      child: const SizedBox(
                        width: 30,
                        height: 32,
                        child: Icon(Icons.remove, color: Colors.white, size: 15),
                      ),
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(9),
                      ),
                      onTap: () => widget.cart.increment(item.product.id),
                      child: const SizedBox(
                        width: 30,
                        height: 32,
                        child: Icon(Icons.add, color: Colors.white, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '₹${lineTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillCard() {
    final isFree = widget.cart.deliveryFee == 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'BILL DETAILS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: _textMuted,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'COD AVAILABLE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8D6E00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Item Total', style: TextStyle(color: _textMuted)),
              Text(
                '₹${widget.cart.subtotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Delivery Fee (Free above ₹499)',
                style: TextStyle(color: _textMuted),
              ),
              Text(
                isFree
                    ? 'FREE'
                    : '₹${widget.cart.deliveryFee.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isFree ? _accentGreen : _textDark,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: _borderColor),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'To Pay',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                  color: _textDark,
                ),
              ),
              Text(
                '₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: _forestGreen,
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
    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Your Cart',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.cart,
        builder: (context, _) {
          if (widget.cart.items.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildFreeDeliveryBar(widget.cart.subtotal),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  itemCount: widget.cart.items.length,
                  itemBuilder: (_, i) =>
                      _buildCartItemRow(widget.cart.items[i]),
                ),
              ),
              _buildBillCard(),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: SizedBox(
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
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(
                        'Proceed to COD · ₹${widget.cart.grandTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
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
