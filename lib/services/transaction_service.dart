/// ------------------------------------------------------------
/// SellTrack
/// File: transaction_service.dart
/// Module: Service
/// Purpose: Sales Transaction Business Logic
///
/// Database Schema Version: 10
///
/// Report Status:
/// 0 = Chưa báo cáo
/// 1 = Đã báo cáo
///
/// Sync Status:
/// 0 = Chưa đồng bộ Firebase
/// 1 = Đã đồng bộ Firebase
///
/// Author: OpenAI + Mr Quân
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/product.dart';
import '../models/transaction_model.dart';

class TransactionService {
  TransactionService._();

  static final TransactionService instance =
      TransactionService._();

  // ============================================================
  // Normalize User / Store
  // ============================================================

  String _normalizeUserCode(String value) {
    return value.trim().toUpperCase();
  }

  String _normalizeStoreCode(String value) {
    return value.trim().toUpperCase();
  }

  // ============================================================
  // Save Transaction
  // ============================================================

  Future<int> saveTransaction(
    TransactionModel transaction,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.insert(
      DBTables.salesTransaction,
      transaction.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.replace,
    );
  }

  // ============================================================
  // Save Sale
  //
  // New sale:
  // reportStatus = 0
  // syncStatus   = 0
  // ============================================================

  Future<int> saveSale({
    required Product product,
    required int qty,
    required String storeCode,
    required String userCode,
  }) async {
    final now = DateTime.now();

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final txnNo =
        'TXN'
        '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final transaction = TransactionModel(
      txnNo: txnNo,
      txnDateTime: now.toIso8601String(),
      storeCode: normalizedStore,
      userCode: normalizedUser,
      barcode: product.barcode,
      skuCode: product.skuCode,
      productName: product.name,
      brand: product.brand,
      category: product.category,
      uom: product.uom,
      unitPrice: product.price,
      qty: qty,
      amount: product.price * qty,

      // Firebase sync
      syncStatus: 0,

      // PG report
      reportStatus: 0,

      createdAt: now.toIso8601String(),
      updatedAt: now.toIso8601String(),
    );

    debugPrint('');
    debugPrint('========================================');
    debugPrint('SAVE TRANSACTION');
    debugPrint('TXN No        : $txnNo');
    debugPrint('User Code     : $normalizedUser');
    debugPrint('Store Code    : $normalizedStore');
    debugPrint('Barcode       : ${product.barcode}');
    debugPrint('SKU           : ${product.skuCode}');
    debugPrint('Qty           : $qty');
    debugPrint('Amount        : ${product.price * qty}');
    debugPrint('Report Status : 0');
    debugPrint('Sync Status   : 0');
    debugPrint('========================================');

    return saveTransaction(transaction);
  }

  // ============================================================
  // Submit Today's Report
  //
  // Only changes report_status.
  //
  // IMPORTANT:
  // sync_status is NOT changed here.
  // Firebase synchronization remains independent.
  // ============================================================

  Future<int> submitTodayReport({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final updated = await db.update(
      DBTables.salesTransaction,
      {
        'report_status': 1,
        'updated_at':
            now.toIso8601String(),
      },
      where: '''
        txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 0
      ''',
      whereArgs: [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );

    debugPrint('');
    debugPrint('========================================');
    debugPrint('SUBMIT TODAY REPORT');
    debugPrint('User Code     : $normalizedUser');
    debugPrint('Store Code    : $normalizedStore');
    debugPrint('Submitted     : $updated transactions');
    debugPrint('Report Status : 0 → 1');
    debugPrint('Sync Status   : unchanged');
    debugPrint('========================================');

    return updated;
  }

  // ============================================================
  // Pending Report Count
  //
  // Number of scanned products not yet submitted.
  // ============================================================

  Future<int> getPendingReportCount({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS pending_count
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 0
      ''',
      [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );

    return (result.first['pending_count'] as num?)
            ?.toInt() ??
        0;
  }

  // ============================================================
  // Today Transactions
  //
  // Returns ALL scanned transactions for Daily Report.
  //
  // This includes:
  // - Submitted
  // - Pending
  // ============================================================

  Future<List<TransactionModel>>
      getTodayTransactions({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final result = await db.rawQuery(
      '''
      SELECT *
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
      ORDER BY txn_datetime DESC
      ''',
      [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );

    return result
        .map(TransactionModel.fromMap)
        .toList();
  }

  // ============================================================
  // Month-to-Date Transactions
  //
  // Returns ALL transactions.
  // ============================================================

  Future<List<TransactionModel>>
      getMonthTransactions({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final firstDayOfMonth = DateTime(
      now.year,
      now.month,
      1,
    );

    final startOfTomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final result = await db.rawQuery(
      '''
      SELECT *
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
      ORDER BY txn_datetime DESC
      ''',
      [
        firstDayOfMonth.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );

    return result
        .map(TransactionModel.fromMap)
        .toList();
  }

  // ============================================================
  // MTD Sales
  //
  // IMPORTANT:
  // Only SUBMITTED transactions are counted.
  //
  // report_status = 1
  //
  // sync_status is intentionally ignored.
  // This allows Home KPI to work offline.
  // ============================================================

  Future<double> getMtdSales({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final firstDayOfMonth = DateTime(
      now.year,
      now.month,
      1,
    );

    final startOfTomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final result = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS transaction_count,
        COALESCE(SUM(amount), 0) AS mtd_sales
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 1
      ''',
      [
        firstDayOfMonth.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );

    final row =
        result.isNotEmpty
            ? result.first
            : <String, dynamic>{};

    final value =
        (row['mtd_sales'] as num?)
                ?.toDouble() ??
            0.0;

    debugPrint('');
    debugPrint('========================================');
    debugPrint('MTD SALES QUERY');
    debugPrint('User Code     : $normalizedUser');
    debugPrint('Store Code    : $normalizedStore');
    debugPrint('Submitted Only: YES');
    debugPrint('MTD Sales     : $value');
    debugPrint('========================================');

    return value;
  }

  // ============================================================
  // Pending Firebase Sync
  //
  // IMPORTANT:
  // This remains independent from Report Status.
  // ============================================================

  Future<List<TransactionModel>>
      getPendingTransactions() async {
    final db =
        await DatabaseHelper.instance.database;

    final result = await db.query(
      DBTables.salesTransaction,
      where: 'sync_status = ?',
      whereArgs: [0],
      orderBy: 'txn_datetime ASC',
    );

    return result
        .map(TransactionModel.fromMap)
        .toList();
  }

  // ============================================================
  // Transactions By Date
  // ============================================================

  Future<List<TransactionModel>>
      getTransactionsByDate({
    required String date,
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    final result = await db.rawQuery(
      '''
      SELECT *
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime LIKE ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
      ORDER BY txn_datetime DESC
      ''',
      [
        '$date%',
        normalizedUser,
        normalizedStore,
      ],
    );

    return result
        .map(TransactionModel.fromMap)
        .toList();
  }

  // ============================================================
  // Mark Synced
  // ============================================================

  Future<int> markAsSynced(
    int id,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.update(
      DBTables.salesTransaction,
      {
        'sync_status': 1,
        'updated_at':
            DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Delete Transaction
  // ============================================================

  Future<int> deleteTransaction(
    int id,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    return db.delete(
      DBTables.salesTransaction,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Clear Today Transactions
  //
  // IMPORTANT:
  // Clear only current User + Store.
  // ============================================================

  Future<int> clearTodayTransactions({
    required String userCode,
    required String storeCode,
  }) async {
    final db =
        await DatabaseHelper.instance.database;

    final now = DateTime.now();

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final normalizedUser =
        _normalizeUserCode(userCode);

    final normalizedStore =
        _normalizeStoreCode(storeCode);

    return db.delete(
      DBTables.salesTransaction,
      where: '''
        txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
      ''',
      whereArgs: [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        normalizedUser,
        normalizedStore,
      ],
    );
  }
}