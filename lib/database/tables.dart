/// ------------------------------------------------------------
/// SellTrack
/// File: tables.dart
/// Module: Database
/// Purpose: SQLite table name definitions
///
/// Database Schema Version : V10
/// ------------------------------------------------------------

class DBTables {
  DBTables._();

  // ============================================================
  // Legacy
  // ============================================================

  /// Legacy inventory table.
  ///
  /// Deprecated since Database Schema V6.
  /// New development MUST use:
  /// - inventory_period
  /// - inventory_period_detail
  static const String inventory = 'inventory';

  // ============================================================
  // Master Tables
  // ============================================================

  static const String product = 'product';

  static const String store = 'store';

  static const String msl = 'msl';

  static const String userProfile = 'user_profile';

  static const String kpiTarget = 'kpi_target';

  static const String appConfig = 'app_config';

  // ============================================================
  // Sales Transaction
  // ============================================================

  static const String salesTransaction =
      'sales_transaction';

  // ============================================================
  // Inventory Transaction
  // ============================================================

  static const String inventoryTransaction =
      'inventory_transaction';

  // ============================================================
  // Inventory Engine
  // ============================================================

  static const String inventoryPeriod =
      'inventory_period';

  static const String inventoryPeriodDetail =
      'inventory_period_detail';

  static const String inventoryGoodsReceived =
      'inventory_goods_received';

  // ============================================================
  // Future / Reserved
  // ============================================================

  /// Reserved for future sync logging.
  ///
  /// No CREATE TABLE is currently defined.
  static const String syncLog = 'sync_log';
}