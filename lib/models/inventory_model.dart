/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_model.dart
/// Module: Inventory
/// Purpose: Inventory Entity Model
///
/// Database Schema Version : V6
/// Compatible Table        : inventory (Legacy)
///
/// NOTE
/// - Đồng bộ với CreateTables.inventoryTable
/// - Không còn product_code
/// - Không còn remark
/// ------------------------------------------------------------

class InventoryModel {
  final int? id;

  /// Product
  final String barcode;
  final String skuCode;
  final String productName;

  /// Store / User
  final String storeCode;
  final String userCode;

  /// Inventory Qty
  final int qty;

  /// Sync
  final int syncStatus;

  /// Audit
  final DateTime createdAt;
  final DateTime updatedAt;

  const InventoryModel({
    this.id,
    required this.barcode,
    required this.skuCode,
    required this.productName,
    required this.storeCode,
    required this.userCode,
    required this.qty,
    this.syncStatus = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InventoryModel.fromMap(Map<String, dynamic> map) {
    return InventoryModel(
      id: map['id'] as int?,
      barcode: map['barcode'] ?? '',
      skuCode: map['sku_code'] ?? '',
      productName: map['product_name'] ?? '',
      storeCode: map['store_code'] ?? '',
      userCode: map['user_code'] ?? '',
      qty: (map['qty'] as num?)?.toInt() ?? 0,
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(
        map['created_at'] ??
            DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updated_at'] ??
            DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': productName,
      'store_code': storeCode,
      'user_code': userCode,
      'qty': qty,
      'sync_status': syncStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  InventoryModel copyWith({
    int? id,
    String? barcode,
    String? skuCode,
    String? productName,
    String? storeCode,
    String? userCode,
    int? qty,
    int? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryModel(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      storeCode: storeCode ?? this.storeCode,
      userCode: userCode ?? this.userCode,
      qty: qty ?? this.qty,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return '''
InventoryModel(
  id: $id,
  barcode: $barcode,
  skuCode: $skuCode,
  productName: $productName,
  storeCode: $storeCode,
  userCode: $userCode,
  qty: $qty,
  syncStatus: $syncStatus,
  createdAt: $createdAt,
  updatedAt: $updatedAt
)
''';
  }
}