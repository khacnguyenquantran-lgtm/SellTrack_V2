/// ------------------------------------------------------------
/// SellTrack
/// File: database_indexes.dart
/// Module: Database
/// Purpose: SQLite index definitions
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'tables.dart';

class DatabaseIndexes {
  DatabaseIndexes._();

  // ============================================================
  // Product Master
  // ============================================================

  static const String productBarcodeIndex = '''
CREATE INDEX IF NOT EXISTS idx_product_barcode
ON ${DBTables.product}(barcode);
''';

  static const String productSkuIndex = '''
CREATE INDEX IF NOT EXISTS idx_product_sku
ON ${DBTables.product}(sku_code);
''';

  // ============================================================
  // Store Master
  // ============================================================

  static const String storeCodeIndex = '''
CREATE INDEX IF NOT EXISTS idx_store_code
ON ${DBTables.store}(store_code);
''';

  // ============================================================
  // MSL Master
  // ============================================================

  static const String mslStoreSkuIndex = '''
CREATE INDEX IF NOT EXISTS idx_msl_store_sku
ON ${DBTables.msl}(store_code, sku_code);
''';

  // ============================================================
  // Sales Transaction
  // ============================================================

  static const String salesTxnDateTimeIndex = '''
CREATE INDEX IF NOT EXISTS idx_sales_txn_datetime
ON ${DBTables.salesTransaction}(txn_datetime);
''';

  static const String salesTxnStoreIndex = '''
CREATE INDEX IF NOT EXISTS idx_sales_txn_store
ON ${DBTables.salesTransaction}(store_code);
''';

  static const String salesTxnBarcodeIndex = '''
CREATE INDEX IF NOT EXISTS idx_sales_txn_barcode
ON ${DBTables.salesTransaction}(barcode);
''';

  static const String salesTxnSyncIndex = '''
CREATE INDEX IF NOT EXISTS idx_sales_txn_sync
ON ${DBTables.salesTransaction}(sync_status);
''';

  static const String salesTxnNoIndex = '''
CREATE INDEX IF NOT EXISTS idx_sales_txn_no
ON ${DBTables.salesTransaction}(txn_no);
''';

  // ============================================================
  // Inventory Transaction
  // ============================================================

  static const String inventoryTxnDateTimeIndex = '''
CREATE INDEX IF NOT EXISTS idx_inventory_txn_datetime
ON ${DBTables.inventoryTransaction}(txn_datetime);
''';

  static const String inventoryTxnStoreIndex = '''
CREATE INDEX IF NOT EXISTS idx_inventory_txn_store
ON ${DBTables.inventoryTransaction}(store_code);
''';

  static const String inventoryTxnBarcodeIndex = '''
CREATE INDEX IF NOT EXISTS idx_inventory_txn_barcode
ON ${DBTables.inventoryTransaction}(barcode);
''';

  static const String inventoryTxnSyncIndex = '''
CREATE INDEX IF NOT EXISTS idx_inventory_txn_sync
ON ${DBTables.inventoryTransaction}(sync_status);
''';

  static const String inventoryTxnNoIndex = '''
CREATE INDEX IF NOT EXISTS idx_inventory_txn_no
ON ${DBTables.inventoryTransaction}(txn_no);
''';
}