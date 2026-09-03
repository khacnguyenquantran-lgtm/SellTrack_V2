/// ------------------------------------------------------------
/// SellTrack V5
/// File: goods_received_repository.dart
/// Module: Inventory
/// Purpose: SQLite Repository for Goods Received
///
/// Database Schema Version : V7
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Insert Goods Received transaction
/// - Insert Goods Received batch
/// - Get GR by Inventory Period
/// - Get GR by Barcode
/// - Calculate Total GR
///
/// NOTE:
/// - Repository ONLY handles database access.
/// - Business logic belongs to GoodsReceivedService.
/// - UI must NOT access SQLite directly.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';

class GoodsReceivedRepository {
  GoodsReceivedRepository._();

  static final GoodsReceivedRepository instance =
      GoodsReceivedRepository._();

  // ============================================================
  // Database
  // ============================================================

  Future<Database> get _db async {
    return DatabaseHelper.instance.database;
  }

  // ============================================================
  // INSERT ONE GOODS RECEIVED TRANSACTION
  // ============================================================

  Future<int> insertGoodsReceived({
    required String periodId,
    required String barcode,
    String? skuCode,
    String? productName,
    required int receivedQty,
    double unitPrice = 0,
    double totalValue = 0,
    required String importBatchId,
    DateTime? receivedAt,
  }) async {
    if (barcode.trim().isEmpty) {
      throw ArgumentError('Barcode cannot be empty.');
    }

    if (receivedQty <= 0) {
      throw ArgumentError(
        'Received quantity must be greater than 0.',
      );
    }

    final db = await _db;

    final now = DateTime.now();
    final receivedTime =
        receivedAt ?? now;

    final id = await db.insert(
      DBTables.inventoryGoodsReceived,
      {
        'period_id': periodId,
        'barcode': barcode.trim(),
        'sku_code': skuCode,
        'product_name': productName,
        'received_qty': receivedQty,
        'unit_price': unitPrice,
        'total_value': totalValue,
        'received_at': receivedTime.toIso8601String(),
        'import_batch_id': importBatchId,
        'created_at': now.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    debugPrint('========================================');
    debugPrint('GOODS RECEIVED INSERTED');
    debugPrint('ID          : $id');
    debugPrint('Period      : $periodId');
    debugPrint('Barcode     : $barcode');
    debugPrint('Qty         : $receivedQty');
    debugPrint('Batch       : $importBatchId');
    debugPrint('========================================');

    return id;
  }

  // ============================================================
  // INSERT GOODS RECEIVED BATCH
  // ============================================================

  Future<int> insertGoodsReceivedBatch({
    required String periodId,
    required String importBatchId,
    required List<Map<String, dynamic>> items,
    DateTime? receivedAt,
  }) async {
    if (periodId.trim().isEmpty) {
      throw ArgumentError('Period ID cannot be empty.');
    }

    if (importBatchId.trim().isEmpty) {
      throw ArgumentError(
        'Import Batch ID cannot be empty.',
      );
    }

    if (items.isEmpty) {
      throw ArgumentError(
        'Goods Received batch cannot be empty.',
      );
    }

    final db = await _db;

    final now = DateTime.now();
    final receivedTime =
        receivedAt ?? now;

    return db.transaction<int>((txn) async {
      // ----------------------------------------------------------
      // Prevent duplicate import batch
      // ----------------------------------------------------------

      final existingBatch = await txn.query(
        DBTables.inventoryGoodsReceived,
        columns: ['id'],
        where: 'import_batch_id = ?',
        whereArgs: [importBatchId],
        limit: 1,
      );

      if (existingBatch.isNotEmpty) {
        throw StateError(
          'Import batch already exists: $importBatchId',
        );
      }

      int insertedCount = 0;

      for (final item in items) {
        final barcode =
            (item['barcode'] ?? '').toString().trim();

        final receivedQty =
            (item['received_qty'] as num?)?.toInt() ?? 0;

        if (barcode.isEmpty) {
          throw ArgumentError(
            'Barcode cannot be empty.',
          );
        }

        if (receivedQty <= 0) {
          throw ArgumentError(
            'Received quantity must be greater than 0 '
            'for barcode $barcode.',
          );
        }

        final skuCode =
            item['sku_code']?.toString();

        final productName =
            item['product_name']?.toString();

        final unitPrice =
            (item['unit_price'] as num?)?.toDouble() ?? 0;

        final totalValue =
            (item['total_value'] as num?)?.toDouble() ?? 0;

        await txn.insert(
          DBTables.inventoryGoodsReceived,
          {
            'period_id': periodId,
            'barcode': barcode,
            'sku_code': skuCode,
            'product_name': productName,
            'received_qty': receivedQty,
            'unit_price': unitPrice,
            'total_value': totalValue,
            'received_at':
                receivedTime.toIso8601String(),
            'import_batch_id': importBatchId,
            'created_at':
                now.toIso8601String(),
          },
          conflictAlgorithm:
              ConflictAlgorithm.abort,
        );

        insertedCount++;
      }

      debugPrint('========================================');
      debugPrint('GOODS RECEIVED BATCH INSERTED');
      debugPrint('Period       : $periodId');
      debugPrint('Batch        : $importBatchId');
      debugPrint('Rows         : $insertedCount');
      debugPrint('========================================');

      return insertedCount;
    });
  }

  // ============================================================
  // GET GOODS RECEIVED BY PERIOD
  // ============================================================

  Future<List<Map<String, dynamic>>> getGoodsReceivedByPeriod({
    required String periodId,
  }) async {
    final db = await _db;

    return db.query(
      DBTables.inventoryGoodsReceived,
      where: 'period_id = ?',
      whereArgs: [periodId],
      orderBy: 'received_at ASC, id ASC',
    );
  }

  // ============================================================
  // GET GOODS RECEIVED BY BARCODE
  // ============================================================

  Future<List<Map<String, dynamic>>> getGoodsReceivedByBarcode({
    required String periodId,
    required String barcode,
  }) async {
    final db = await _db;

    return db.query(
      DBTables.inventoryGoodsReceived,
      where: '''
        period_id = ?
        AND barcode = ?
      ''',
      whereArgs: [
        periodId,
        barcode,
      ],
      orderBy: 'received_at ASC, id ASC',
    );
  }

  // ============================================================
  // GET TOTAL GOODS RECEIVED BY PERIOD
  // ============================================================

  Future<int> getTotalGoodsReceived({
    required String periodId,
  }) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(received_qty), 0) AS total_qty
      FROM ${DBTables.inventoryGoodsReceived}
      WHERE period_id = ?
      ''',
      [periodId],
    );

    return (result.first['total_qty'] as num?)?.toInt() ?? 0;
  }

  // ============================================================
  // GET TOTAL GOODS RECEIVED BY BARCODE
  // ============================================================

  Future<int> getTotalGoodsReceivedByBarcode({
    required String periodId,
    required String barcode,
  }) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(received_qty), 0) AS total_qty
      FROM ${DBTables.inventoryGoodsReceived}
      WHERE period_id = ?
        AND barcode = ?
      ''',
      [
        periodId,
        barcode,
      ],
    );

    return (result.first['total_qty'] as num?)?.toInt() ?? 0;
  }

  // ============================================================
  // GET TOTAL VALUE BY PERIOD
  // ============================================================

  Future<double> getTotalGoodsReceivedValue({
    required String periodId,
  }) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(total_value), 0) AS total_value
      FROM ${DBTables.inventoryGoodsReceived}
      WHERE period_id = ?
      ''',
      [periodId],
    );

    return (result.first['total_value'] as num?)
            ?.toDouble() ??
        0;
  }

  // ============================================================
  // GET IMPORT BATCHES
  // ============================================================

  Future<List<Map<String, dynamic>>> getImportBatches({
    required String periodId,
  }) async {
    final db = await _db;

    return db.rawQuery(
      '''
      SELECT
        import_batch_id,
        MIN(received_at) AS received_at,
        COUNT(*) AS row_count,
        SUM(received_qty) AS total_qty
      FROM ${DBTables.inventoryGoodsReceived}
      WHERE period_id = ?
      GROUP BY import_batch_id
      ORDER BY MIN(received_at) ASC
      ''',
      [periodId],
    );
  }
}