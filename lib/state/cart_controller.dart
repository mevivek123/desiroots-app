import 'package:flutter/foundation.dart';
import '../services/raipur_roots_api.dart';

class CartItem {
  final ProductItem product;
  final String batchId;
  int quantity;

  CartItem({
    required this.product,
    required this.batchId,
    this.quantity = 1,
  });

  double get lineTotal => product.sellingPrice * quantity;
}

class CartController extends ChangeNotifier {
  static const String defaultBatchId = 'c91f1b32-8e4c-11ef-9a2b-0242ac120002';

  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee => _items.isEmpty ? 0.0 : (subtotal >= 499 ? 0.0 : 20.0);

  double get grandTotal => subtotal + deliveryFee;

  void addItem(ProductItem product, {String? batchId}) {
    final existing = _items[product.id];
    if (existing != null) {
      if (existing.quantity < product.availableStock) {
        existing.quantity += 1;
      }
    } else {
      _items[product.id] = CartItem(
        product: product,
        batchId: batchId ?? defaultBatchId,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void increment(String productId) {
    final item = _items[productId];
    if (item != null && item.quantity < item.product.availableStock) {
      item.quantity += 1;
      notifyListeners();
    }
  }

  void decrement(String productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}