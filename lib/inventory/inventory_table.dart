/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_table.dart
/// Module: Database
/// Purpose: Inventory Table Definition
/// Database Schema Version: V5
/// ------------------------------------------------------------

class InventoryTable {
  InventoryTable._();

  static const String tableName = 'inventory';

  // Columns
  static const String id = 'id';

  static const String barcode = 'barcode';
  static const String productCode = 'product_code';
  static const String productName = 'product_name';

  static const String storeCode = 'store_code';
  static const String userCode = 'user_code';

  static const String qty = 'qty';

  static const String remark = 'remark';

  /// 0 = Pending
  /// 1 = Synced
  /// -1 = Error
  static const String syncStatus = 'sync_status';

  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';

  static const String createTable = '''
CREATE TABLE $tableName (

$id INTEGER PRIMARY KEY AUTOINCREMENT,

$barcode TEXT NOT NULL,
$productCode TEXT NOT NULL,
$productName TEXT NOT NULL,

$storeCode TEXT NOT NULL,
$userCode TEXT NOT NULL,

$qty INTEGER NOT NULL,

$remark TEXT,

$syncStatus INTEGER NOT NULL DEFAULT 0,

$createdAt TEXT NOT NULL,
$updatedAt TEXT NOT NULL

);
''';
}