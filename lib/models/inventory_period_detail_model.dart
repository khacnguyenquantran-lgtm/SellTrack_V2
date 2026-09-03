/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_period_detail_model.dart
/// Module: Inventory Engine
/// Purpose: Inventory Period Detail Entity
///
/// Database Schema Version : V6
/// Architecture            : ADR-001
///
/// Table:
///   inventory_period_detail
///
/// NOTE:
/// - Một SKU chỉ có một dòng trong một inventory period.
/// - Opening / Closing / Received được quản lý tại đây.
/// ------------------------------------------------------------

class InventoryPeriodDetailModel {
  final int? id;

  final String periodId;

  final String barcode;

  final String? skuCode;

  final String? productName;

  /// Tồn đầu kỳ
  final int? openingQty;

  /// Tồn cuối kỳ
  final int? closingQty;

  /// Hàng nhận trong kỳ
  final int receivedQty;

  /// Sell-out lý thuyết
  final int actualSellout;

  /// Thời điểm scan gần nhất
  final DateTime? lastScanTime;

  const InventoryPeriodDetailModel({
    this.id,
    required this.periodId,
    required this.barcode,
    this.skuCode,
    this.productName,
    this.openingQty,
    this.closingQty,
    this.receivedQty = 0,
    this.actualSellout = 0,
    this.lastScanTime,
  });

  // ============================================================
  // From SQLite Map
  // ============================================================

  factory InventoryPeriodDetailModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return InventoryPeriodDetailModel(
      id: map['id'] as int?,
      periodId: map['period_id'] as String? ?? '',
      barcode: map['barcode'] as String? ?? '',
      skuCode: map['sku_code'] as String?,
      productName: map['product_name'] as String?,
      openingQty: (map['opening_qty'] as num?)?.toInt(),
      closingQty: (map['closing_qty'] as num?)?.toInt(),
      receivedQty:
          (map['received_qty'] as num?)?.toInt() ?? 0,
      actualSellout:
          (map['actual_sellout'] as num?)?.toInt() ?? 0,
      lastScanTime: map['last_scan_time'] != null
          ? DateTime.parse(
              map['last_scan_time'] as String,
            )
          : null,
    );
  }

  // ============================================================
  // To SQLite Map
  // ============================================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'period_id': periodId,
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': productName,
      'opening_qty': openingQty,
      'closing_qty': closingQty,
      'received_qty': receivedQty,
      'actual_sellout': actualSellout,
      'last_scan_time':
          lastScanTime?.toIso8601String(),
    };
  }

  // ============================================================
  // Copy With
  // ============================================================

  InventoryPeriodDetailModel copyWith({
    int? id,
    String? periodId,
    String? barcode,
    String? skuCode,
    String? productName,
    int? openingQty,
    int? closingQty,
    int? receivedQty,
    int? actualSellout,
    DateTime? lastScanTime,
  }) {
    return InventoryPeriodDetailModel(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      openingQty: openingQty ?? this.openingQty,
      closingQty: closingQty ?? this.closingQty,
      receivedQty: receivedQty ?? this.receivedQty,
      actualSellout:
          actualSellout ?? this.actualSellout,
      lastScanTime:
          lastScanTime ?? this.lastScanTime,
    );
  }

  // ============================================================
  // To String
  // ============================================================

  @override
  String toString() {
    return '''
InventoryPeriodDetailModel(
  id: $id,
  periodId: $periodId,
  barcode: $barcode,
  skuCode: $skuCode,
  productName: $productName,
  openingQty: $openingQty,
  closingQty: $closingQty,
  receivedQty: $receivedQty,
  actualSellout: $actualSellout,
  lastScanTime: $lastScanTime
)
''';
  }
}