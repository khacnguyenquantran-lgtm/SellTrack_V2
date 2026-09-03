/// ------------------------------------------------------------
/// SellTrack
/// File: create_tables.dart
/// Module: Database
/// Purpose: SQLite CREATE TABLE definitions
///
/// Database Schema Version : V10
/// Inventory Engine        : ADR-001
/// Model Standard          : V1.0
///
/// NOTE:
/// - This file ONLY contains CREATE TABLE statements.
/// - Database migration logic belongs to migrations.dart.
/// - Index creation belongs to migrations.dart.
/// ------------------------------------------------------------

import 'tables.dart';

class CreateTables {
  CreateTables._();

  // ============================================================
  // Legacy Inventory Table
  //
  // Deprecated since Database Schema V6.
  // New development MUST use:
  //   - inventory_period
  //   - inventory_period_detail
  // ============================================================

  static const String inventoryTable = '''
CREATE TABLE ${DBTables.inventory} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  barcode TEXT NOT NULL,
  sku_code TEXT,
  product_name TEXT,
  store_code TEXT NOT NULL,
  user_code TEXT NOT NULL,
  qty INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER DEFAULT 0,
  created_at TEXT,
  updated_at TEXT,
  UNIQUE(barcode, store_code, user_code)
);
''';

  // ============================================================
  // Product Master
  // ============================================================

  static const String productTable = '''
CREATE TABLE ${DBTables.product} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  barcode TEXT NOT NULL UNIQUE,
  sku_code TEXT NOT NULL,
  product_name TEXT NOT NULL,
  brand TEXT,
  category TEXT,
  uom TEXT,
  carton_qty INTEGER DEFAULT 0,
  unit_price REAL DEFAULT 0,
  focus_7 INTEGER DEFAULT 0,
  focus_8 INTEGER DEFAULT 0,
  focus_9 INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT 1
);
''';

  // ============================================================
  // Store Master
  // ============================================================

  static const String storeTable = '''
CREATE TABLE ${DBTables.store} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_code TEXT NOT NULL UNIQUE,
  store_name TEXT NOT NULL,
  account TEXT,
  sub_account TEXT,
  region TEXT,
  province TEXT,
  district TEXT,
  address TEXT,
  is_active INTEGER DEFAULT 1
);
''';

  // ============================================================
  // Must Stock List (MSL)
  // ============================================================

  static const String mslTable = '''
CREATE TABLE ${DBTables.msl} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_code TEXT NOT NULL,
  sku_code TEXT NOT NULL,
  msl INTEGER DEFAULT 1,
  UNIQUE(store_code, sku_code)
);
''';

  // ============================================================
  // Sales Transaction
  //
  // sync_status:
  //   0 = Chưa đồng bộ Firebase
  //   1 = Đã đồng bộ Firebase
  //
  // report_status:
  //   0 = Chưa báo cáo
  //   1 = Đã báo cáo
  // ============================================================

  static const String salesTransactionTable = '''
CREATE TABLE ${DBTables.salesTransaction} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  txn_no TEXT NOT NULL,
  txn_datetime TEXT NOT NULL,
  store_code TEXT NOT NULL,
  user_code TEXT,
  barcode TEXT NOT NULL,
  sku_code TEXT NOT NULL,
  product_name TEXT NOT NULL,
  brand TEXT,
  category TEXT,
  uom TEXT,
  unit_price REAL NOT NULL,
  qty INTEGER NOT NULL,
  amount REAL NOT NULL,
  sync_status INTEGER DEFAULT 0,
  report_status INTEGER DEFAULT 0,
  created_at TEXT,
  updated_at TEXT
);
''';

  // ============================================================
  // Inventory Transaction
  // ============================================================

  static const String inventoryTransactionTable = '''
CREATE TABLE ${DBTables.inventoryTransaction} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  txn_no TEXT NOT NULL,
  txn_datetime TEXT NOT NULL,
  store_code TEXT NOT NULL,
  user_code TEXT,
  barcode TEXT NOT NULL,
  sku_code TEXT NOT NULL,
  product_name TEXT NOT NULL,
  brand TEXT,
  category TEXT,
  uom TEXT,
  unit_price REAL DEFAULT 0,
  qty INTEGER NOT NULL,
  amount REAL DEFAULT 0,
  sync_status INTEGER DEFAULT 0,
  created_at TEXT,
  updated_at TEXT
);
''';

  // ============================================================
  // Inventory Period (Header)
  // ============================================================

  static const String inventoryPeriodTable = '''
CREATE TABLE ${DBTables.inventoryPeriod} (
  period_id TEXT PRIMARY KEY,
  store_code TEXT NOT NULL,
  user_code TEXT NOT NULL,
  period_name TEXT,
  period_start TEXT NOT NULL,
  period_end TEXT,
  status TEXT NOT NULL,
  created_at TEXT NOT NULL,
  closed_at TEXT,
  synced INTEGER DEFAULT 0
);
''';

  // ============================================================
  // Inventory Period Detail
  // ============================================================

  static const String inventoryPeriodDetailTable = '''
CREATE TABLE ${DBTables.inventoryPeriodDetail} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  period_id TEXT NOT NULL,
  barcode TEXT NOT NULL,
  sku_code TEXT,
  product_name TEXT,
  opening_qty INTEGER,
  closing_qty INTEGER,
  received_qty INTEGER DEFAULT 0,
  actual_sellout INTEGER DEFAULT 0,
  last_scan_time TEXT,
  UNIQUE(period_id, barcode),
  FOREIGN KEY(period_id)
    REFERENCES ${DBTables.inventoryPeriod}(period_id)
);
''';

  // ============================================================
  // Inventory Goods Received
  // ============================================================

  static const String inventoryGoodsReceivedTable = '''
CREATE TABLE ${DBTables.inventoryGoodsReceived} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  period_id TEXT NOT NULL,
  barcode TEXT NOT NULL,
  sku_code TEXT,
  product_name TEXT,
  received_qty INTEGER NOT NULL,
  unit_price REAL DEFAULT 0,
  total_value REAL DEFAULT 0,
  received_at TEXT NOT NULL,
  import_batch_id TEXT,
  created_at TEXT NOT NULL,
  FOREIGN KEY(period_id)
    REFERENCES ${DBTables.inventoryPeriod}(period_id)
);
''';

  // ============================================================
  // KPI Target Master
  // ============================================================

  static const String kpiTargetTable = '''
CREATE TABLE ${DBTables.kpiTarget} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_code TEXT NOT NULL,
  month_year TEXT NOT NULL,
  target_sales REAL DEFAULT 0,
  target_brand_focus REAL DEFAULT 0,
  working_days INTEGER DEFAULT 26,
  passed_days INTEGER DEFAULT 0,
  UNIQUE(user_code, month_year)
);
''';

  // ============================================================
  // User Profile
  // ============================================================

  static const String userProfileTable = '''
CREATE TABLE ${DBTables.userProfile} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_code TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL,
  cds_code TEXT,
  store_code TEXT,
  store_name TEXT,
  is_active INTEGER DEFAULT 1
);
''';

  // ============================================================
  // Application Configuration
  // ============================================================

  static const String appConfigTable = '''
CREATE TABLE ${DBTables.appConfig} (
  config_key TEXT PRIMARY KEY,
  config_value TEXT
);
''';
}