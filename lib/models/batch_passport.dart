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
  });

  factory BatchPassport.fromJson(Map<String, dynamic> json) {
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
    );
  }
}
