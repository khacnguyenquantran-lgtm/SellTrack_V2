/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_repository.dart
/// Module: Inventory
/// Purpose: SQLite Repository for Inventory Engine
///
/// Database Schema Version : V6
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Inventory Period CRUD
/// - Inventory Period Detail CRUD
/// - Opening Inventory persistence
/// - Closing Inventory persistence
///
/// NOTE:
/// - Repository ONLY handles database access.
/// - Business logic belongs to InventoryService.
/// - UI must NOT access SQLite directly.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/inventory_period_model.dart';
import '../models/inventory_period_detail_model.dart';

class InventoryRepository {
  InventoryRepository._();

  static final InventoryRepository instance =
      InventoryRepository._();

  // ============================================================
  // Database
  // ============================================================

  Future<Database> get _db async {
    return DatabaseHelper.instance.database;
  }

  // ============================================================
  // INVENTORY PERIOD
  // ============================================================

  /// Get currently OPEN inventory period
  /// for a specific store and user.
  Future<InventoryPeriodModel?> getOpenPeriod({
    required String storeCode,
    required String userCode,
  }) async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriod,
      where: '''
        store_code = ?
        AND user_code = ?
        AND status = ?
      ''',
      whereArgs: [
        storeCode,
        userCode,
        'OPEN',
      ],
      orderBy: 'period_start DESC',
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return InventoryPeriodModel.fromMap(
      result.first,
    );
  }

  // ============================================================
  // Get OR Create OPEN Inventory Period
  // ============================================================

  Future<String> getOrCreateOpenPeriod({
    required String storeCode,
    required String userCode,
  }) async {
    final existing = await getOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );

    if (existing != null) {
      debugPrint(
        'InventoryRepository: Existing OPEN period '
        '${existing.periodId}',
      );

      return existing.periodId;
    }

    final now = DateTime.now();

    final periodId =
        'INV_${storeCode}_${userCode}_${now.millisecondsSinceEpoch}';

    final period = InventoryPeriodModel(
      periodId: periodId,
      storeCode: storeCode,
      userCode: userCode,
      periodName: 'Opening Inventory',
      periodStart: now,
      periodEnd: null,
      status: 'OPEN',
      createdAt: now,
      closedAt: null,
      synced: 0,
    );

    await createPeriod(period);

    debugPrint('========================================');
    debugPrint('OPEN INVENTORY PERIOD CREATED');
    debugPrint('Period ID : $periodId');
    debugPrint('Store     : $storeCode');
    debugPrint('User      : $userCode');
    debugPrint('========================================');

    return periodId;
  }

  // ============================================================
  // Get Period By ID
  // ============================================================

  Future<InventoryPeriodModel?> getPeriodById(
    String periodId,
  ) async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriod,
      where: 'period_id = ?',
      whereArgs: [periodId],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return InventoryPeriodModel.fromMap(
      result.first,
    );
  }

  // ============================================================
  // Create Period
  // ============================================================

  Future<void> createPeriod(
    InventoryPeriodModel period,
  ) async {
    final db = await _db;

    debugPrint(
      'InventoryRepository: Creating period '
      '${period.periodId}',
    );

    await db.insert(
      DBTables.inventoryPeriod,
      period.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    debugPrint(
      'InventoryRepository: Period created',
    );
  }

  // ============================================================
  // Update Period
  // ============================================================

  Future<void> updatePeriod(
    InventoryPeriodModel period,
  ) async {
    final db = await _db;

    await db.update(
      DBTables.inventoryPeriod,
      period.toMap(),
      where: 'period_id = ?',
      whereArgs: [period.periodId],
    );
  }

  // ============================================================
  // Close Period
  // ============================================================

  Future<void> closePeriod({
    required String periodId,
    required DateTime closedAt,
  }) async {
    final db = await _db;

    await db.update(
      DBTables.inventoryPeriod,
      {
        'status': 'CLOSED',
        'period_end': closedAt.toIso8601String(),
        'closed_at': closedAt.toIso8601String(),
        'synced': 0,
      },
      where: 'period_id = ?',
      whereArgs: [periodId],
    );

    debugPrint(
      'InventoryRepository: Period closed '
      '$periodId',
    );
  }

  // ============================================================
  // INVENTORY PERIOD DETAIL
  // ============================================================

  /// Find one SKU inside a period by barcode.
  Future<InventoryPeriodDetailModel?> getDetailByBarcode({
    required String periodId,
    required String barcode,
  }) async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriodDetail,
      where: '''
        period_id = ?
        AND barcode = ?
      ''',
      whereArgs: [
        periodId,
        barcode,
      ],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return InventoryPeriodDetailModel.fromMap(
      result.first,
    );
  }

  // ============================================================
  // Get Detail By ID
  // ============================================================

  Future<InventoryPeriodDetailModel?> getDetailById(
    int id,
  ) async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriodDetail,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return InventoryPeriodDetailModel.fromMap(
      result.first,
    );
  }

  // ============================================================
  // Get All Details By Period
  // ============================================================

  Future<List<InventoryPeriodDetailModel>> getDetailsByPeriod(
    String periodId,
  ) async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriodDetail,
      where: 'period_id = ?',
      whereArgs: [periodId],
      orderBy: 'id ASC',
    );

    return result
        .map(
          InventoryPeriodDetailModel.fromMap,
        )
        .toList();
  }

  // ============================================================
  // Save Detail
  // ============================================================

  Future<int> insertDetail(
    InventoryPeriodDetailModel detail,
  ) async {
    final db = await _db;

    final map = detail.toMap();

    // SQLite AUTOINCREMENT
    map.remove('id');

    final id = await db.insert(
      DBTables.inventoryPeriodDetail,
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    debugPrint(
      'InventoryRepository: Detail inserted '
      'id=$id '
      'barcode=${detail.barcode}',
    );

    await markPeriodAsUnsynced(detail.periodId);

    return id;
  }

  // ============================================================
  // Update Detail
  // ============================================================

  Future<int> updateDetail(
    InventoryPeriodDetailModel detail,
  ) async {
    final db = await _db;

    final map = detail.toMap();

    // id is used in WHERE, not UPDATE.
    map.remove('id');

    final count = await db.update(
      DBTables.inventoryPeriodDetail,
      map,
      where: 'id = ?',
      whereArgs: [detail.id],
    );

    debugPrint(
      'InventoryRepository: Detail updated '
      'id=${detail.id} '
      'rows=$count',
    );

    await markPeriodAsUnsynced(detail.periodId);

    return count;
  }

  // ============================================================
  // Save / Update Opening Quantity
  // ============================================================

  Future<void> saveOpening({
    required String periodId,
    required String barcode,
    required String skuCode,
    required String productName,
    required int openingQty,
    DateTime? scanTime,
  }) async {
    final now = scanTime ?? DateTime.now();

    final existing = await getDetailByBarcode(
      periodId: periodId,
      barcode: barcode,
    );

    if (existing == null) {
      final detail = InventoryPeriodDetailModel(
        periodId: periodId,
        barcode: barcode,
        skuCode: skuCode,
        productName: productName,
        openingQty: openingQty,
        closingQty: null,
        receivedQty: 0,
        actualSellout: 0,
        lastScanTime: now,
      );

      await insertDetail(detail);

      debugPrint('========================================');
      debugPrint('OPENING INVENTORY SAVED');
      debugPrint('Period ID   : $periodId');
      debugPrint('Barcode     : $barcode');
      debugPrint('SKU         : $skuCode');
      debugPrint('Opening Qty : $openingQty');
      debugPrint('========================================');

      return;
    }

    final updated = existing.copyWith(
      skuCode: skuCode,
      productName: productName,
      openingQty: openingQty,
      lastScanTime: now,
    );

    await updateDetail(updated);

    debugPrint(
      'InventoryRepository: Opening UPDATE '
      '$barcode = $openingQty',
    );
  }

  // ============================================================
  // Save / Update Closing Quantity
  // ============================================================

  Future<void> saveClosing({
    required String periodId,
    required String barcode,
    required String skuCode,
    required String productName,
    required int closingQty,
    DateTime? scanTime,
  }) async {
    final now = scanTime ?? DateTime.now();

    final existing = await getDetailByBarcode(
      periodId: periodId,
      barcode: barcode,
    );

    if (existing == null) {
      final detail = InventoryPeriodDetailModel(
        periodId: periodId,
        barcode: barcode,
        skuCode: skuCode,
        productName: productName,
        openingQty: null,
        closingQty: closingQty,
        receivedQty: 0,
        actualSellout: 0,
        lastScanTime: now,
      );

      await insertDetail(detail);

      return;
    }

    final updated = existing.copyWith(
      skuCode: skuCode,
      productName: productName,
      closingQty: closingQty,
      lastScanTime: now,
    );

    await updateDetail(updated);
  }

  // ============================================================
  // Save / Add Received Quantity
  // ============================================================

  Future<void> saveReceived({
    required String periodId,
    required String barcode,
    required String skuCode,
    required String productName,
    required int receivedQty,
    DateTime? scanTime,
  }) async {
    if (receivedQty < 0) {
      throw ArgumentError(
        'receivedQty cannot be negative',
      );
    }

    final now = scanTime ?? DateTime.now();

    final existing = await getDetailByBarcode(
      periodId: periodId,
      barcode: barcode,
    );

    if (existing == null) {
      final detail = InventoryPeriodDetailModel(
        periodId: periodId,
        barcode: barcode,
        skuCode: skuCode,
        productName: productName,
        openingQty: 0,
        closingQty: null,
        receivedQty: receivedQty,
        actualSellout: 0,
        lastScanTime: now,
      );

      await insertDetail(detail);

      debugPrint('========================================');
      debugPrint('RECEIVED INVENTORY INSERT');
      debugPrint('Period ID    : $periodId');
      debugPrint('Barcode      : $barcode');
      debugPrint('SKU          : $skuCode');
      debugPrint('Received Qty : $receivedQty');
      debugPrint('========================================');

      return;
    }

    final newReceivedQty = existing.receivedQty + receivedQty;

    final updated = existing.copyWith(
      skuCode: skuCode,
      productName: productName,
      receivedQty: newReceivedQty,
      lastScanTime: now,
    );

    await updateDetail(updated);

    debugPrint('========================================');
    debugPrint('RECEIVED INVENTORY UPDATE');
    debugPrint('Period ID       : $periodId');
    debugPrint('Barcode         : $barcode');
    debugPrint('SKU             : $skuCode');
    debugPrint('Previous Qty    : ${existing.receivedQty}');
    debugPrint('Added Qty       : $receivedQty');
    debugPrint('Total Received  : $newReceivedQty');
    debugPrint('========================================');
  }

  // ============================================================
  // UPDATE RECEIVED QUANTITY (Direct Method)
  // ============================================================

  Future<void> updateReceivedQty({
    required String periodId,
    required String barcode,
    required int receivedQty,
  }) async {
    final existing = await getDetailByBarcode(
      periodId: periodId,
      barcode: barcode,
    );

    if (existing == null) {
      throw StateError(
        'Không tìm thấy sản phẩm với barcode $barcode trong kỳ kiểm kê này.',
      );
    }

    final updated = existing.copyWith(
      receivedQty: receivedQty,
      lastScanTime: DateTime.now(),
    );

    await updateDetail(updated);

    debugPrint('========================================');
    debugPrint('RECEIVED QTY UPDATED DIRECTLY');
    debugPrint('Period ID   : $periodId');
    debugPrint('Barcode     : $barcode');
    debugPrint('Received Qty: $receivedQty');
    debugPrint('========================================');
  }

  // ============================================================
  // Calculate Theoretical Sell-out
  // ============================================================

  int calculateTheoreticalSellout(
    InventoryPeriodDetailModel detail,
  ) {
    final opening = detail.openingQty ?? 0;
    final received = detail.receivedQty;
    final closing = detail.closingQty ?? 0;

    return opening + received - closing;
  }

  // ============================================================
  // Update Actual Sell-out
  // ============================================================

  Future<void> updateActualSellout({
    required int id,
    required int actualSellout,
  }) async {
    final db = await _db;

    await db.update(
      DBTables.inventoryPeriodDetail,
      {
        'actual_sellout': actualSellout,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Count Details
  // ============================================================

  Future<int> getDetailCount(
    String periodId,
  ) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM ${DBTables.inventoryPeriodDetail}
      WHERE period_id = ?
      ''',
      [periodId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================================
  // Mark Inventory Period As Unsynced
  // ============================================================

  Future<void> markPeriodAsUnsynced(
    String periodId,
  ) async {
    final db = await _db;

    await db.update(
      DBTables.inventoryPeriod,
      {
        'synced': 0,
      },
      where: 'period_id = ?',
      whereArgs: [periodId],
    );

    debugPrint(
      'InventoryRepository: Period marked unsynced '
      '$periodId',
    );
  }

  // Get Unsynced Inventory Periods
  Future<List<InventoryPeriodModel>> getUnsyncedPeriods() async {
    final db = await _db;

    final result = await db.query(
      DBTables.inventoryPeriod,
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );

    return result
        .map(
          InventoryPeriodModel.fromMap,
        )
        .toList();
  }

  // ============================================================
  // Mark Inventory Period As Synced
  // ============================================================

  Future<void> markPeriodAsSynced(
    String periodId,
  ) async {
    final db = await _db;

    await db.update(
      DBTables.inventoryPeriod,
      {
        'synced': 1,
      },
      where: 'period_id = ?',
      whereArgs: [periodId],
    );

    debugPrint(
      'InventoryRepository: Period synced '
      '$periodId',
    );
  }
  
  // ============================================================
  // Delete Detail
  // ============================================================

  Future<void> deleteDetail(
    int id,
  ) async {
    final db = await _db;

    await db.delete(
      DBTables.inventoryPeriodDetail,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Delete Period
  // ============================================================

  Future<void> deletePeriod(
    String periodId,
  ) async {
    final db = await _db;

    await db.transaction(
      (txn) async {
        await txn.delete(
          DBTables.inventoryPeriodDetail,
          where: 'period_id = ?',
          whereArgs: [periodId],
        );

        await txn.delete(
          DBTables.inventoryPeriod,
          where: 'period_id = ?',
          whereArgs: [periodId],
        );
      },
    );

    debugPrint(
      'InventoryRepository: Period deleted '
      '$periodId',
    );
  }
}