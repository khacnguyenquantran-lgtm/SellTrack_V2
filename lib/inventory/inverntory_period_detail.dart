import '../constants/date_format.dart';

/// ------------------------------------------------------------
/// SellTrack
/// File: inventory_period_detail.dart
/// Module: Inventory
/// Purpose: Inventory Period Detail Model
///
/// One record represents one SKU in one Inventory Period.
///
/// Database Schema Version : V6
/// Model Version           : V1.1
/// ------------------------------------------------------------

class InventoryPeriodDetail {
  final int? id;

  final String periodId;

  final String barcode;

  final String? skuCode;

  final String? productName;

  final int? openingQty;

  final int? closingQty;

  final int receivedQty;

  final int actualSellout;

  final DateTime? lastScanTime;

  /// Reason recorded when Opening Qty is 0 or 1.
  ///
  /// Standard values:
  /// - SAI_GIA_MUA
  /// - OOS_NHA_MAY
  /// - CHO_BO_SUNG
  ///
  /// This field is part of the PG -> CDS data flow.
  final String? lowStockReason;

  const InventoryPeriodDetail({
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
    this.lowStockReason,
  });

  // ==========================================================
  // CopyWith
  // ==========================================================

  InventoryPeriodDetail copyWith({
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
    String? lowStockReason,
  }) {
    return InventoryPeriodDetail(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      openingQty: openingQty ?? this.openingQty,
      closingQty: closingQty ?? this.closingQty,
      receivedQty: receivedQty ?? this.receivedQty,
      actualSellout: actualSellout ?? this.actualSellout,
      lastScanTime: lastScanTime ?? this.lastScanTime,
      lowStockReason: lowStockReason ?? this.lowStockReason,
    );
  }

  // ==========================================================
  // SQLite
  // ==========================================================

  factory InventoryPeriodDetail.fromMap(
    Map<String, dynamic> map,
  ) {
    return InventoryPeriodDetail(
      id: map['id'] as int?,
      periodId: map['period_id'] as String,
      barcode: map['barcode'] as String,
      skuCode: map['sku_code'] as String?,
      productName: map['product_name'] as String?,
      openingQty: map['opening_qty'] as int?,
      closingQty: map['closing_qty'] as int?,
      receivedQty: map['received_qty'] ?? 0,
      actualSellout: map['actual_sellout'] ?? 0,
      lastScanTime: map['last_scan_time'] != null
          ? AppDateFormat.fromIso(
              map['last_scan_time'] as String,
            )
          : null,

      lowStockReason: map['low_stock_reason'] as String?,
    );
  }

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
      'last_scan_time': lastScanTime != null
          ? AppDateFormat.toIso(lastScanTime!)
          : null,

      'low_stock_reason': lowStockReason,
    };
  }

  // ==========================================================
  // JSON
  // ==========================================================

  factory InventoryPeriodDetail.fromJson(
    Map<String, dynamic> json,
  ) {
    return InventoryPeriodDetail.fromMap(json);
  }

  Map<String, dynamic> toJson() => toMap();

  // ==========================================================
  // Computed Properties
  // ==========================================================

  bool get hasOpening => openingQty != null;

  bool get hasClosing => closingQty != null;

  bool get isCompleted =>
      hasOpening && hasClosing;

  bool get isScanned => hasOpening;

  /// Opening Qty 0 or 1 requires a low-stock reason.
  bool get isLowStock =>
      openingQty != null &&
      openingQty! <= 1;

  /// Whether the low-stock reason has been recorded.
  bool get hasLowStockReason =>
      lowStockReason != null &&
      lowStockReason!.isNotEmpty;

  int get theoreticalSellout =>
      (openingQty ?? 0) +
      receivedQty -
      (closingQty ?? 0);

  int get variance =>
      actualSellout - theoreticalSellout;

  double get variancePercent {
    if (theoreticalSellout == 0) return 0;
    return (variance / theoreticalSellout) * 100;
  }

  bool get isMatched => variance == 0;

  bool get hasVariance => variance != 0;

  // ==========================================================
  // Debug
  // ==========================================================

  @override
  String toString() {
    return '''
InventoryPeriodDetail(
barcode          : $barcode
skuCode          : $skuCode
productName      : $productName
openingQty       : $openingQty
receivedQty      : $receivedQty
closingQty       : $closingQty
actualSellout    : $actualSellout
lowStockReason   : $lowStockReason
variance         : $variance
)
''';
  }

  // ==========================================================
  // Equality
  // ==========================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is InventoryPeriodDetail &&
        other.periodId == periodId &&
        other.barcode == barcode;
  }

  @override
  int get hashCode =>
      Object.hash(periodId, barcode);
}