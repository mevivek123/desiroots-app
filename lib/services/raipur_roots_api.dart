import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductItem {
  final String id;
  final String sku;
  final String name;
  final String category;
  final String collectionType;
  final String unitLabel;
  final String? imageUrl;
  final int minOrderQty;
  final int maxOrderQty;
  final double sellingPrice;
  final String manufacturerName;
  final String city;
  final String fssaiLicenseNo;
  final double availableStock;
  final String? batchId;

  ProductItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.collectionType,
    required this.unitLabel,
    this.imageUrl,
    this.minOrderQty = 1,
    this.maxOrderQty = 10,
    required this.sellingPrice,
    required this.manufacturerName,
    required this.city,
    required this.fssaiLicenseNo,
    required this.availableStock,
    this.batchId,
  });

  static int _parseInt(dynamic value, int fallback) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    final parsed = int.tryParse(value.toString());
    if (parsed != null) return parsed;
    final asDouble = double.tryParse(value.toString());
    return asDouble?.toInt() ?? fallback;
  }

  static String? _parseImageUrl(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return trimmed;
  }

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    final minQty = _parseInt(json['min_order_qty'], 1);
    final rawMax = _parseInt(json['max_order_qty'], 10);
    final safeMin = minQty < 1 ? 1 : minQty;
    final safeMax = rawMax < safeMin ? safeMin : rawMax;
    final rawBatchId = json['batch_id']?.toString().trim();

    return ProductItem(
      id: json['id'].toString(),
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      collectionType: json['collection_type']?.toString() ?? '',
      unitLabel: json['unit_label']?.toString() ?? '',
      imageUrl: _parseImageUrl(json['image_url']),
      minOrderQty: safeMin,
      maxOrderQty: safeMax,
      sellingPrice: double.tryParse(json['selling_price'].toString()) ?? 0.0,
      manufacturerName: json['manufacturer_name']?.toString() ?? '',
      city: json['city']?.toString() ?? 'Raipur',
      fssaiLicenseNo: json['fssai_license_no']?.toString() ?? '',
      availableStock: double.tryParse(json['available_stock'].toString()) ?? 0.0,
      batchId: (rawBatchId == null || rawBatchId.isEmpty) ? null : rawBatchId,
    );
  }
}

class RaipurRootsApi {
  static const String baseUrl = 'https://api.savirm.com';
  static const String passportBaseUrl = 'https://raipurroots.savirm.com';

  static String passportUrl(String code) {
    return '$passportBaseUrl/?code=${Uri.encodeComponent(code)}';
  }

  Future<List<ProductItem>> fetchProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/api/v1/products'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load products (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['products'] as List<dynamic>? ?? []);
    return list
        .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> registerOrGetCustomer({
    required String fullName,
    required String phone,
    required String deliveryAddress,
    String? clusterOrSociety,
    String pincode = '492001',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/customers'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'phone': phone,
        'delivery_address': deliveryAddress,
        'cluster_or_society': clusterOrSociety,
        'pincode': pincode,
      }),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['error'] ?? 'Customer registration failed');
    }
    return data['customer'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> placeOrder({
    required String customerId,
    required String deliveryAddress,
    required String productId,
    required String batchId,
    required double quantity,
    String deliverySlot = 'MORNING_FRESH',
    String paymentMethod = 'COD',
    double deliveryFee = 20,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customer_id': customerId,
        'delivery_slot': deliverySlot,
        'payment_method': paymentMethod,
        'delivery_address': deliveryAddress,
        'delivery_fee': deliveryFee,
        'items': [
          {
            'product_id': productId,
            'batch_id': batchId,
            'quantity': quantity,
          }
        ],
      }),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['details'] ?? data['error'] ?? 'Order failed');
    }
    return data;
  }

  Future<Map<String, dynamic>> placeCartOrder({
    required String customerId,
    required String deliveryAddress,
    required List<Map<String, dynamic>> items,
    String deliverySlot = 'MORNING_FRESH',
    String paymentMethod = 'COD',
    double deliveryFee = 20,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customer_id': customerId,
        'delivery_slot': deliverySlot,
        'payment_method': paymentMethod,
        'delivery_address': deliveryAddress,
        'delivery_fee': deliveryFee,
        'items': items,
      }),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['details'] ?? data['error'] ?? 'Order failed');
    }
    return data;
  }
}