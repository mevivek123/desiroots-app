class BatchPassport {
  final String code;
  final String status;
  final String productName;
  final String packSize;
  final String manufacturer;
  final String city;
  final String productionDate;
  final String packingDate;
  final String bestBeforeDate;
  final String fssaiReference;
  final String productionMethod;
  final String rawMaterialOrigin;
  final DeliveryTracking? delivery;

  BatchPassport({
    required this.code,
    required this.status,
    required this.productName,
    required this.packSize,
    required this.manufacturer,
    required this.city,
    required this.productionDate,
    required this.packingDate,
    required this.bestBeforeDate,
    required this.fssaiReference,
    required this.productionMethod,
    required this.rawMaterialOrigin,
    this.delivery,
  });

  factory BatchPassport.fromJson(Map<String, dynamic> json) {
    final deliveryJson = json['delivery'];
    return BatchPassport(
      code: json['code'] ?? '',
      status: json['status'] ?? 'PENDING',
      productName: json['product_name'] ?? '',
      packSize: json['pack_size'] ?? '',
      manufacturer: json['manufacturer'] ?? '',
      city: json['city'] ?? '',
      productionDate: json['production_date'] ?? '',
      packingDate: json['packing_date'] ?? '',
      bestBeforeDate: json['best_before_date'] ?? '',
      fssaiReference: json['fssai_reference'] ?? '',
      productionMethod: json['production_method'] ?? '',
      rawMaterialOrigin: json['raw_material_origin'] ?? '',
      delivery: deliveryJson is Map<String, dynamic>
          ? DeliveryTracking.fromJson(deliveryJson)
          : null,
    );
  }
}

class GeoPointData {
  const GeoPointData({
    required this.lat,
    required this.lng,
    required this.label,
  });

  final double lat;
  final double lng;
  final String label;

  factory GeoPointData.fromJson(Map<String, dynamic> json, String fallbackLabel) {
    return GeoPointData(
      lat: (json['lat'] as num?)?.toDouble() ?? 21.2514,
      lng: (json['lng'] as num?)?.toDouble() ?? 81.6296,
      label: (json['label'] as String?) ?? fallbackLabel,
    );
  }
}

class DeliveryTracking {
  const DeliveryTracking({
    required this.stage,
    required this.etaMinutes,
    required this.origin,
    required this.rider,
    required this.dest,
  });

  final String stage;
  final int etaMinutes;
  final GeoPointData origin;
  final GeoPointData rider;
  final GeoPointData dest;

  factory DeliveryTracking.fromJson(Map<String, dynamic> json) {
    return DeliveryTracking(
      stage: (json['stage'] as String?) ?? 'PACKED',
      etaMinutes: (json['eta_minutes'] as num?)?.toInt() ?? 0,
      origin: GeoPointData.fromJson(
        (json['origin'] as Map<String, dynamic>?) ?? const {},
        'Raipur Hub',
      ),
      rider: GeoPointData.fromJson(
        (json['rider'] as Map<String, dynamic>?) ?? const {},
        'Rider',
      ),
      dest: GeoPointData.fromJson(
        (json['dest'] as Map<String, dynamic>?) ?? const {},
        'Customer',
      ),
    );
  }
}
