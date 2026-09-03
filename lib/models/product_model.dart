/// ------------------------------------------------------------
/// SellTrack
/// File: product_model.dart
/// Module: Models
/// Purpose: Product Master Model
/// Database Schema Version: 8
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

class ProductModel {
  final String barcode;
  final String skuCode;
  final String productName;
  final String brand;
  final String category;
  final String uom;
  final int cartonQty;
  final double unitPrice;

  // ============================================================
  // Brand Focus
  // ============================================================

  /// Focus for July
  final int focus7;

  /// Focus for August
  final int focus8;

  /// Focus for September
  final int focus9;

  final bool isActive;

  const ProductModel({
    required this.barcode,
    required this.skuCode,
    required this.productName,
    required this.brand,
    required this.category,
    required this.uom,
    required this.cartonQty,
    required this.unitPrice,

    // Focus
    this.focus7 = 0,
    this.focus8 = 0,
    this.focus9 = 0,

    required this.isActive,
  });

  // ============================================================
  // Convert Model -> SQLite Map
  // ============================================================

  Map<String, dynamic> toMap() {
    return {
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': productName,
      'brand': brand,
      'category': category,
      'uom': uom,
      'carton_qty': cartonQty,
      'unit_price': unitPrice,

      // Brand Focus
      'focus_7': focus7,
      'focus_8': focus8,
      'focus_9': focus9,

      'is_active': isActive ? 1 : 0,
    };
  }

  // ============================================================
  // Convert SQLite Map -> Model
  // ============================================================

  factory ProductModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return ProductModel(
      barcode: map['barcode'] ?? '',
      skuCode: map['sku_code'] ?? '',
      productName: map['product_name'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] ?? '',
      uom: map['uom'] ?? '',
      cartonQty: (map['carton_qty'] as num?)?.toInt() ?? 0,
      unitPrice:
          (map['unit_price'] as num?)?.toDouble() ?? 0,

      // Brand Focus
      focus7:
          (map['focus_7'] as num?)?.toInt() ?? 0,
      focus8:
          (map['focus_8'] as num?)?.toInt() ?? 0,
      focus9:
          (map['focus_9'] as num?)?.toInt() ?? 0,

      isActive: map['is_active'] is bool
          ? map['is_active'] as bool
          : (map['is_active'] as num?)?.toInt() == 1,
    );
  }

  // ============================================================
  // Clone with new values
  // ============================================================

  ProductModel copyWith({
    String? barcode,
    String? skuCode,
    String? productName,
    String? brand,
    String? category,
    String? uom,
    int? cartonQty,
    double? unitPrice,
    int? focus7,
    int? focus8,
    int? focus9,
    bool? isActive,
  }) {
    return ProductModel(
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      uom: uom ?? this.uom,
      cartonQty: cartonQty ?? this.cartonQty,
      unitPrice: unitPrice ?? this.unitPrice,

      // Focus
      focus7: focus7 ?? this.focus7,
      focus8: focus8 ?? this.focus8,
      focus9: focus9 ?? this.focus9,

      isActive: isActive ?? this.isActive,
    );
  }

  // ============================================================
  // To String
  // ============================================================

  @override
  String toString() {
    return 'ProductModel('
        'barcode: $barcode, '
        'skuCode: $skuCode, '
        'productName: $productName, '
        'brand: $brand, '
        'category: $category, '
        'uom: $uom, '
        'cartonQty: $cartonQty, '
        'unitPrice: $unitPrice, '
        'focus7: $focus7, '
        'focus8: $focus8, '
        'focus9: $focus9, '
        'isActive: $isActive'
        ')';
  }
}