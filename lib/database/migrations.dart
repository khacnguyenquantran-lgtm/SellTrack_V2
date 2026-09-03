/// ------------------------------------------------------------
/// SellTrack
/// File: migrations.dart
/// Module: Database
/// Purpose: Database schema migrations
///
/// Database Schema Version: 10
/// Author: OpenAI + Mr Quân
/// Since: V1.0
///
/// IMPORTANT:
/// - NEVER drop existing tables.
/// - NEVER delete existing data.
/// - Only upgrade schema.
/// - Each migration runs only when oldVersion < targetVersion
///   AND newVersion >= targetVersion.
/// - Existing tables/columns are checked before creation.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'create_tables.dart';
import 'tables.dart';

class DatabaseMigrations {
  DatabaseMigrations._();

  // ============================================================
  // Upgrade Database
  // ============================================================

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    debugPrint('');
    debugPrint('========================================');
    debugPrint('SELLTRACK DATABASE MIGRATION');
    debugPrint('Old Version : $oldVersion');
    debugPrint('New Version : $newVersion');
    debugPrint('========================================');

    try {
      // --------------------------------------------------------
      // V2
      // --------------------------------------------------------

      if (oldVersion < 2 && newVersion >= 2) {
        await _upgradeToV2(db);
      }

      // --------------------------------------------------------
      // V3
      // --------------------------------------------------------

      if (oldVersion < 3 && newVersion >= 3) {
        await _upgradeToV3(db);
      }

      // --------------------------------------------------------
      // V4
      // --------------------------------------------------------

      if (oldVersion < 4 && newVersion >= 4) {
        await _upgradeToV4(db);
      }

      // --------------------------------------------------------
      // V5
      // --------------------------------------------------------

      if (oldVersion < 5 && newVersion >= 5) {
        await _upgradeToV5(db);
      }

      // --------------------------------------------------------
      // V6
      // --------------------------------------------------------

      if (oldVersion < 6 && newVersion >= 6) {
        await _upgradeToV6(db);
      }

      // --------------------------------------------------------
      // V7
      // --------------------------------------------------------

      if (oldVersion < 7 && newVersion >= 7) {
        await _upgradeToV7(db);
      }

      // --------------------------------------------------------
      // V8
      // --------------------------------------------------------

      if (oldVersion < 8 && newVersion >= 8) {
        await _upgradeToV8(db);
      }

      // --------------------------------------------------------
      // V9
      // --------------------------------------------------------

      if (oldVersion < 9 && newVersion >= 9) {
        await _upgradeToV9(db);
      }

      // --------------------------------------------------------
      // V10
      // --------------------------------------------------------

      if (oldVersion < 10 && newVersion >= 10) {
        await _upgradeToV10(db);
      }

      debugPrint('');
      debugPrint('========================================');
      debugPrint('DATABASE MIGRATION COMPLETED');
      debugPrint('Final Version : $newVersion');
      debugPrint('========================================');
      debugPrint('');
    } catch (e, stackTrace) {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('DATABASE MIGRATION FAILED');
      debugPrint('========================================');
      debugPrint('Error : $e');
      debugPrint('Stack : $stackTrace');
      debugPrint('========================================');
      debugPrint('');

      rethrow;
    }
  }

  // ============================================================
  // Helper : Check Table
  // ============================================================

  static Future<bool> _tableExists(
    Database db,
    String tableName,
  ) async {
    final result = await db.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
        AND name = ?
      LIMIT 1
      ''',
      [tableName],
    );

    return result.isNotEmpty;
  }

  // ============================================================
  // Helper : Check Column
  // ============================================================

  static Future<bool> _columnExists(
    Database db,
    String tableName,
    String columnName,
  ) async {
    final result = await db.rawQuery(
      'PRAGMA table_info($tableName)',
    );

    for (final row in result) {
      final name = row['name']?.toString();

      if (name == columnName) {
        return true;
      }
    }

    return false;
  }

  // ============================================================
  // Version 2
  //
  // User Profile
  // KPI Target
  // ============================================================

  static Future<void> _upgradeToV2(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V2');

    // ----------------------------------------------------------
    // User Profile
    // ----------------------------------------------------------

    final userProfileExists = await _tableExists(
      db,
      DBTables.userProfile,
    );

    if (!userProfileExists) {
      await db.execute(
        CreateTables.userProfileTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.userProfile}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.userProfile} already exists',
      );
    }

    // ----------------------------------------------------------
    // KPI Target
    // ----------------------------------------------------------

    final kpiTargetExists = await _tableExists(
      db,
      DBTables.kpiTarget,
    );

    if (!kpiTargetExists) {
      await db.execute(
        CreateTables.kpiTargetTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.kpiTarget}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.kpiTarget} already exists',
      );
    }

    debugPrint('✓ Version 2 completed.');
  }

  // ============================================================
  // Version 3
  //
  // Reserved
  // ============================================================

  static Future<void> _upgradeToV3(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V3');

    // No schema change.

    debugPrint('✓ Version 3 completed.');
  }

  // ============================================================
  // Version 4
  //
  // Reserved
  // ============================================================

  static Future<void> _upgradeToV4(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V4');

    // No schema change.

    debugPrint('✓ Version 4 completed.');
  }

  // ============================================================
  // Version 5
  //
  // Inventory Transaction
  // ============================================================

  static Future<void> _upgradeToV5(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V5');

    final exists = await _tableExists(
      db,
      DBTables.inventoryTransaction,
    );

    if (!exists) {
      await db.execute(
        CreateTables.inventoryTransactionTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.inventoryTransaction}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.inventoryTransaction} already exists',
      );
    }

    debugPrint('✓ Version 5 completed.');
  }

  // ============================================================
  // Version 6
  //
  // Inventory Period Engine
  // ============================================================

  static Future<void> _upgradeToV6(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V6');

    // ----------------------------------------------------------
    // Inventory Period
    // ----------------------------------------------------------

    final periodExists = await _tableExists(
      db,
      DBTables.inventoryPeriod,
    );

    if (!periodExists) {
      await db.execute(
        CreateTables.inventoryPeriodTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.inventoryPeriod}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.inventoryPeriod} already exists',
      );
    }

    // ----------------------------------------------------------
    // Inventory Period Detail
    // ----------------------------------------------------------

    final detailExists = await _tableExists(
      db,
      DBTables.inventoryPeriodDetail,
    );

    if (!detailExists) {
      await db.execute(
        CreateTables.inventoryPeriodDetailTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.inventoryPeriodDetail}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.inventoryPeriodDetail} already exists',
      );
    }

    // ----------------------------------------------------------
    // Indexes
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

    debugPrint('✓ Version 6 completed.');
  }

  // ============================================================
  // Version 7
  //
  // Goods Received Transaction
  // ============================================================

  static Future<void> _upgradeToV7(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V7');

    // ----------------------------------------------------------
    // Goods Received
    // ----------------------------------------------------------

    final exists = await _tableExists(
      db,
      DBTables.inventoryGoodsReceived,
    );

    if (!exists) {
      await db.execute(
        CreateTables.inventoryGoodsReceivedTable,
      );

      debugPrint(
        '  ✓ Created ${DBTables.inventoryGoodsReceived}',
      );
    } else {
      debugPrint(
        '  - ${DBTables.inventoryGoodsReceived} already exists',
      );
    }

    // ----------------------------------------------------------
    // Indexes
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

    debugPrint('✓ Version 7 completed.');
  }

  // ============================================================
  // Version 8
  //
  // Product Focus
  //
  // Focus 7 = July
  // Focus 8 = August
  // Focus 9 = September
  // ============================================================

  static Future<void> _upgradeToV8(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V8');

    // ----------------------------------------------------------
    // Focus 7
    // ----------------------------------------------------------

    final focus7Exists = await _columnExists(
      db,
      DBTables.product,
      'focus_7',
    );

    if (!focus7Exists) {
      await db.execute('''
        ALTER TABLE ${DBTables.product}
        ADD COLUMN focus_7 INTEGER DEFAULT 0
      ''');

      debugPrint('  ✓ Added product.focus_7');
    } else {
      debugPrint('  - product.focus_7 already exists');
    }

    // ----------------------------------------------------------
    // Focus 8
    // ----------------------------------------------------------

    final focus8Exists = await _columnExists(
      db,
      DBTables.product,
      'focus_8',
    );

    if (!focus8Exists) {
      await db.execute('''
        ALTER TABLE ${DBTables.product}
        ADD COLUMN focus_8 INTEGER DEFAULT 0
      ''');

      debugPrint('  ✓ Added product.focus_8');
    } else {
      debugPrint('  - product.focus_8 already exists');
    }

    // ----------------------------------------------------------
    // Focus 9
    // ----------------------------------------------------------

    final focus9Exists = await _columnExists(
      db,
      DBTables.product,
      'focus_9',
    );

    if (!focus9Exists) {
      await db.execute('''
        ALTER TABLE ${DBTables.product}
        ADD COLUMN focus_9 INTEGER DEFAULT 0
      ''');

      debugPrint('  ✓ Added product.focus_9');
    } else {
      debugPrint('  - product.focus_9 already exists');
    }

    debugPrint('✓ Version 8 completed.');
  }

  // ============================================================
  // Version 9
  //
  // User Store Name
  // ============================================================

  static Future<void> _upgradeToV9(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V9');

    final exists = await _columnExists(
      db,
      DBTables.userProfile,
      'store_name',
    );

    if (!exists) {
      await db.execute('''
        ALTER TABLE ${DBTables.userProfile}
        ADD COLUMN store_name TEXT
      ''');

      debugPrint(
        '  ✓ Added user_profile.store_name',
      );
    } else {
      debugPrint(
        '  - user_profile.store_name already exists',
      );
    }

    debugPrint('✓ Version 9 completed.');
  }

  // ============================================================
  // Version 10
  //
  // Sales Report Status
  //
  // 0 = Chưa báo cáo
  // 1 = Đã báo cáo
  // ============================================================

  static Future<void> _upgradeToV10(
    Database db,
  ) async {
    debugPrint('→ Upgrade Database to V10');

    final exists = await _columnExists(
      db,
      DBTables.salesTransaction,
      'report_status',
    );

    if (!exists) {
      await db.execute('''
        ALTER TABLE ${DBTables.salesTransaction}
        ADD COLUMN report_status INTEGER DEFAULT 0
      ''');

      debugPrint(
        '  ✓ Added sales_transaction.report_status',
      );
    } else {
      debugPrint(
        '  - sales_transaction.report_status already exists',
      );
    }

    debugPrint('✓ Version 10 completed.');
  }
}