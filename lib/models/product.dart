/// ------------------------------------------------------------
/// SellTrack
/// File: product.dart
/// Module: Model
/// Purpose: Product Master Model
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

class Product {
  /// Barcode used for scanning
  final String barcode;

  /// Internal SKU code
  final String skuCode;

  /// Product name
  final String name;

  /// Brand name
  final String brand;

  /// Category
  final String category;

  /// Unit of Measure
  final String uom;

  /// Selling price
  final double price;

  /// Focus for July
  final int focus7;

  /// Focus for August
  final int focus8;

  /// Focus for September
  final int focus9;

  /// Active / Inactive
  final bool active;

  const Product({
    required this.barcode,
    required this.skuCode,
    required this.name,
    required this.brand,
    required this.category,
    required this.uom,
    required this.price,
    this.focus7 = 0,
    this.focus8 = 0,
    this.focus9 = 0,
    this.active = true,
  });

  // ============================================================
  // Copy With
  // ============================================================

  Product copyWith({
    String? barcode,
    String? skuCode,
    String? name,
    String? brand,
    String? category,
    String? uom,
    double? price,
    int? focus7,
    int? focus8,
    int? focus9,
    bool? active,
  }) {
    return Product(
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      uom: uom ?? this.uom,
      price: price ?? this.price,
      focus7: focus7 ?? this.focus7,
      focus8: focus8 ?? this.focus8,
      focus9: focus9 ?? this.focus9,
      active: active ?? this.active,
    );
  }

  // ============================================================
  // Convert Object -> Map
  // ============================================================

  Map<String, dynamic> toMap() {
    return {
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': name,
      'brand': brand,
      'category': category,
      'uom': uom,
      'unit_price': price,

      // Focus
      'focus_7': focus7,
      'focus_8': focus8,
      'focus_9': focus9,

      'is_active': active ? 1 : 0,
    };
  }

  // ============================================================
  // Convert Map -> Object
  // ============================================================

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      barcode: map['barcode'] ?? '',
      skuCode: map['sku_code'] ?? '',
      name: map['product_name'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] ?? '',
      uom: map['uom'] ?? '',
      price: (map['unit_price'] as num?)?.toDouble() ?? 0,

      // Focus
      focus7: (map['focus_7'] as num?)?.toInt() ?? 0,
      focus8: (map['focus_8'] as num?)?.toInt() ?? 0,
      focus9: (map['focus_9'] as num?)?.toInt() ?? 0,

      active: (map['is_active'] ?? 1) == 1,
    );
  }

  // ============================================================
  // To String
  // ============================================================

  @override
  String toString() {
    return 'Product('
        'barcode: $barcode, '
        'skuCode: $skuCode, '
        'name: $name, '
        'price: $price, '
        'focus7: $focus7, '
        'focus8: $focus8, '
        'focus9: $focus9'
        ')';
  }

  // ============================================================
  // Equality
  // ============================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Product &&
        other.barcode == barcode &&
        other.skuCode == skuCode &&
        other.name == name &&
        other.brand == brand &&
        other.category == category &&
        other.uom == uom &&
        other.price == price &&
        other.focus7 == focus7 &&
        other.focus8 == focus8 &&
        other.focus9 == focus9 &&
        other.active == active;
  }

  // ============================================================
  // Hash Code
  // ============================================================

  @override
  int get hashCode {
    return Object.hash(
      barcode,
      skuCode,
      name,
      brand,
      category,
      uom,
      price,
      focus7,
      focus8,
      focus9,
      active,
    );
  }
}