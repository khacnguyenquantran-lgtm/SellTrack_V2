/// ------------------------------------------------------------
/// SellTrack
/// File: database_helper.dart
/// Module: Database
/// Purpose: SQLite database initialization & query helpers
///
/// Database Schema Version: 10
/// Author: OpenAI + Mr Quân
/// Since: V1.0
///
/// IMPORTANT:
/// - SQLite Schema Version = 10
/// - NEVER delete existing user data during upgrade.
/// - Database upgrade is handled by DatabaseMigrations.
/// - New database must be created with the complete V10 schema.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'create_tables.dart';
import 'database_indexes.dart';
import 'migrations.dart';
import 'tables.dart';
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  // ============================================================
  // DATABASE VERSION
  // ============================================================

  /// SellTrack V5 project
  /// SQLite Schema Version = V10
  static const int databaseVersion = 10;

  static const String databaseName = 'selltrack.db';

  // ============================================================
  // DATABASE INSTANCE
  // ============================================================

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();

    return _database!;
  }

  // ============================================================
  // INIT DATABASE
  // ============================================================

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(
      databasePath,
      databaseName,
    );

    debugPrint('');
    debugPrint('========================================');
    debugPrint('SELLTRACK DATABASE');
    debugPrint('========================================');
    debugPrint('Database Path : $path');
    debugPrint('Schema Version: $databaseVersion');
    debugPrint('========================================');
    debugPrint('');

    return openDatabase(
      path,

      // --------------------------------------------------------
      // IMPORTANT
      // --------------------------------------------------------
      version: databaseVersion,

      // --------------------------------------------------------
      // New installation
      // --------------------------------------------------------
      onCreate: _onCreate,

      // --------------------------------------------------------
      // Existing installation
      // --------------------------------------------------------
      onUpgrade: _onUpgrade,
    );
  }

  // ============================================================
  // CREATE DATABASE
  //
  // New installation must receive the COMPLETE V10 schema.
  // ============================================================

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    debugPrint('');
    debugPrint('========================================');
    debugPrint('CREATING SELLTRACK DATABASE');
    debugPrint('========================================');
    debugPrint('Schema Version : $databaseVersion');
    debugPrint('========================================');

    // ==========================================================
    // MASTER TABLES
    // ==========================================================

    await db.execute(
      CreateTables.productTable,
    );

    await db.execute(
      CreateTables.storeTable,
    );

    await db.execute(
      CreateTables.mslTable,
    );

    await db.execute(
      CreateTables.userProfileTable,
    );

    await db.execute(
      CreateTables.kpiTargetTable,
    );

    await db.execute(
      CreateTables.appConfigTable,
    );

    // ==========================================================
    // SALES
    // ==========================================================

    await db.execute(
      CreateTables.salesTransactionTable,
    );

    // ==========================================================
    // INVENTORY
    //
    // V10 uses the current Inventory Engine:
    //
    // inventory_transaction
    // inventory_period
    // inventory_period_detail
    // inventory_goods_received
    // ==========================================================

    await db.execute(
      CreateTables.inventoryTransactionTable,
    );

    await db.execute(
      CreateTables.inventoryPeriodTable,
    );

    await db.execute(
      CreateTables.inventoryPeriodDetailTable,
    );

    await db.execute(
      CreateTables.inventoryGoodsReceivedTable,
    );

    // ==========================================================
    // INDEXES
    // ==========================================================

    // ----------------------------------------------------------
    // Product
    // ----------------------------------------------------------

    await db.execute(
      DatabaseIndexes.productBarcodeIndex,
    );

    await db.execute(
      DatabaseIndexes.productSkuIndex,
    );

    // ----------------------------------------------------------
    // Store
    // ----------------------------------------------------------

    await db.execute(
      DatabaseIndexes.storeCodeIndex,
    );

    // ----------------------------------------------------------
    // MSL
    // ----------------------------------------------------------

    await db.execute(
      DatabaseIndexes.mslStoreSkuIndex,
    );

    // ----------------------------------------------------------
    // Sales Transaction
    // ----------------------------------------------------------

    await db.execute(
      DatabaseIndexes.salesTxnDateTimeIndex,
    );

    await db.execute(
      DatabaseIndexes.salesTxnStoreIndex,
    );

    await db.execute(
      DatabaseIndexes.salesTxnBarcodeIndex,
    );

    await db.execute(
      DatabaseIndexes.salesTxnSyncIndex,
    );

    await db.execute(
      DatabaseIndexes.salesTxnNoIndex,
    );

    // ----------------------------------------------------------
    // Inventory Transaction
    // ----------------------------------------------------------

    await db.execute(
      DatabaseIndexes.inventoryTxnDateTimeIndex,
    );

    await db.execute(
      DatabaseIndexes.inventoryTxnStoreIndex,
    );

    await db.execute(
      DatabaseIndexes.inventoryTxnBarcodeIndex,
    );

    await db.execute(
      DatabaseIndexes.inventoryTxnSyncIndex,
    );

    await db.execute(
      DatabaseIndexes.inventoryTxnNoIndex,
    );

    // ----------------------------------------------------------
    // Inventory Period
    // ----------------------------------------------------------

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_period_store_user
      ON ${DBTables.inventoryPeriod}
      (store_code, user_code)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_period_detail_period
      ON ${DBTables.inventoryPeriodDetail}
      (period_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_period_detail_barcode
      ON ${DBTables.inventoryPeriodDetail}
      (period_id, barcode)
    ''');

    // ----------------------------------------------------------
    // Goods Received
    // ----------------------------------------------------------

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_gr_period
      ON ${DBTables.inventoryGoodsReceived}
      (period_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_gr_barcode
      ON ${DBTables.inventoryGoodsReceived}
      (period_id, barcode)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_inventory_gr_batch
      ON ${DBTables.inventoryGoodsReceived}
      (import_batch_id)
    ''');

    debugPrint('');
    debugPrint('========================================');
    debugPrint('SELLTRACK DATABASE CREATED');
    debugPrint('Schema Version : $databaseVersion');
    debugPrint('========================================');
    debugPrint('');
  }

  // ============================================================
  // UPGRADE DATABASE
  // ============================================================

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    debugPrint('');
    debugPrint('========================================');
    debugPrint('SELLTRACK DATABASE UPGRADE');
    debugPrint('========================================');
    debugPrint('Old Version : $oldVersion');
    debugPrint('New Version : $newVersion');
    debugPrint('========================================');

    await DatabaseMigrations.upgrade(
      db,
      oldVersion,
      newVersion,
    );

    debugPrint('');
    debugPrint('========================================');
    debugPrint('SELLTRACK DATABASE UPGRADE FINISHED');
    debugPrint('Version : $newVersion');
    debugPrint('========================================');
    debugPrint('');
  }

  // ============================================================
  // STORE QUERIES
  // ============================================================

  /// Lấy tất cả cửa hàng.
  ///
  /// Dùng cho Admin / Manager / CDS.
  Future<List<Map<String, dynamic>>> getAllStores() async {
    final db = await database;

    return await db.query(
      DBTables.store,
    );
  }

  // ============================================================
  // STORE QUERY BY ROLE
  // ============================================================

  /// Lấy cửa hàng theo Role và Store Code.
  ///
  /// Dùng cho PG / Sales.
  Future<List<Map<String, dynamic>>> getStoresByRole({
    required String role,
    String? storeCode,
  }) async {
    final db = await database;

    if (role.toUpperCase() == 'CDS') {
      return await db.query(
        DBTables.store,
      );
    }

    if (storeCode == null || storeCode.trim().isEmpty) {
      return [];
    }

    return await db.query(
      DBTables.store,
      where: 'store_code = ?',
      whereArgs: [
        storeCode.trim(),
      ],
    );
  }

  // ============================================================
  // USER PROFILE
  // ============================================================

  /// Lấy User Profile theo user code.
  Future<Map<String, dynamic>?> getUserProfile(
    String userCode,
  ) async {
    final db = await database;

    final result = await db.query(
      DBTables.userProfile,
      where: 'user_code = ?',
      whereArgs: [
        userCode.trim(),
      ],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }
  // ============================================================
  // GET STORE BY CODE
  // ============================================================

  Future<Map<String, dynamic>?> getStoreByCode(
    String storeCode,
  ) async {
    final db = await database;

    final result = await db.query(
      DBTables.store,
      where: 'store_code = ?',
      whereArgs: [
        storeCode.trim(),
      ],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }

  // ============================================================
  // GET STORES FOR USER
  //
  // ADMIN / MANAGER
  //   -> All stores
  //
  // Other users
  //   -> Store assigned to userStoreCode
  //
  // Empty store code
  //   -> No stores
  // ============================================================

  Future<List<Map<String, dynamic>>> getStoresForUser({
    required String role,
    required String userStoreCode,
  }) async {
    final db = await database;

    final normalizedRole = role.trim().toUpperCase();
    final normalizedStoreCode =
        userStoreCode.trim().toUpperCase();

    // ----------------------------------------------------------
    // ADMIN / MANAGER
    // ----------------------------------------------------------

    if (normalizedRole == 'ADMIN' ||
        normalizedRole == 'MANAGER') {
      return await db.query(
        DBTables.store,
        orderBy: 'store_name ASC',
      );
    }

    // ----------------------------------------------------------
    // Other roles without store
    // ----------------------------------------------------------

    if (normalizedStoreCode.isEmpty) {
      return [];
    }

    // ----------------------------------------------------------
    // Assigned Store
    // ----------------------------------------------------------

    final result = await db.query(
      DBTables.store,
      where: 'UPPER(TRIM(store_code)) = ?',
      whereArgs: [
        normalizedStoreCode,
      ],
      limit: 1,
    );

    // ----------------------------------------------------------
    // IMPORTANT:
    // Do NOT generate a fake store name from store_code.
    //
    // Store Master must come from the real Store Master data.
    // If it has not been synced yet, return empty.
    // ----------------------------------------------------------

    return result;
  }
  // ============================================================
  // UPSERT STORE MASTER
  // ============================================================
  //
  // Used by Store Master Sync:
  // Firebase -> SQLite
  //
  // store_code is the technical key.
  // store_name is the real display name.
  // ============================================================

  Future<void> upsertStore(
    Map<String, dynamic> store,
  ) async {
    final db = await database;

    final storeCode =
        (store['store_code'] ?? '')
            .toString()
            .trim()
            .toUpperCase();

    if (storeCode.isEmpty) {
      return;
    }

    final storeName =
        (store['store_name'] ?? '')
            .toString()
            .trim();

    // Store Master requires a real store name.
    // Never create a fake name from store_code.
    if (storeName.isEmpty) {
      debugPrint(
        'Store Master skipped: missing store_name '
        '(store_code=$storeCode)',
      );
      return;
    }

    final isActiveValue = store['is_active'];

    int isActive = 1;

    if (isActiveValue is bool) {
      isActive = isActiveValue ? 1 : 0;
    } else if (isActiveValue is num) {
      isActive = isActiveValue.toInt();
    } else if (isActiveValue != null) {
      isActive =
          isActiveValue.toString().toLowerCase() == 'true'
              ? 1
              : 0;
    }

    final values = <String, dynamic>{
      'store_code': storeCode,
      'store_name': storeName,
      'account':
          (store['account'] ?? '').toString().trim(),
      'sub_account':
          (store['sub_account'] ?? '').toString().trim(),
      'region':
          (store['region'] ?? '').toString().trim(),
      'province':
          (store['province'] ?? '').toString().trim(),
      'district':
          (store['district'] ?? '').toString().trim(),
      'address':
          (store['address'] ?? '').toString().trim(),
      'is_active': isActive,
    };

    final existing = await db.query(
      DBTables.store,
      columns: ['id'],
      where: 'UPPER(TRIM(store_code)) = ?',
      whereArgs: [storeCode],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert(
        DBTables.store,
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      debugPrint(
        'STORE INSERTED: $storeCode | $storeName',
      );
    } else {
      await db.update(
        DBTables.store,
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );

      debugPrint(
        'STORE UPDATED: $storeCode | $storeName',
      );
    }
  }

  // ============================================================
  // CLOSE DATABASE
  // ============================================================

  /// Chỉ dùng khi thật sự cần đóng database.
  ///
  /// KHÔNG xóa dữ liệu.
  Future<void> close() async {
    if (_database == null) {
      return;
    }

    await _database!.close();

    _database = null;

    debugPrint(
      'SellTrack SQLite database closed.',
    );
  }
}