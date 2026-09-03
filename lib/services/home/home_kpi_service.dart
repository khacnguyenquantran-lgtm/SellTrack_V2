/// ------------------------------------------------------------
/// SellTrack
/// File: home_kpi_service.dart
/// Module: Home KPI
///
/// Purpose:
/// - Calculate dynamic Home KPI
/// - CẦN BÁN
/// - BRAND FOCUS
/// - Today's Sales
/// - Today's Brand Focus Sales
/// - Estimated remaining working days
///
/// Business Rules:
///
/// CẦN BÁN
/// = (Monthly Target - Sales MTD)
///   / Remaining Working Days
///
/// BRAND FOCUS
/// = (Brand Focus Target - Brand Focus Sales MTD)
///   / Remaining Working Days
///
/// Remaining Working Days:
/// - Estimated from real calendar date.
/// - Approximation: 6 working days / 7 calendar days.
/// - Independent from sales transactions.
/// - Independent from whether PG has opened the app.
///
/// Today Sales:
/// - Only sales transactions from TODAY.
///
/// Today Brand Focus:
/// - Only Brand Focus sales transactions from TODAY.
///
/// Offline:
/// - All calculations use local SQLite.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../../database/database_helper.dart';
import '../../database/tables.dart';
import 'home_kpi_model.dart';

class HomeKpiService {
  HomeKpiService._();

  static final HomeKpiService instance = HomeKpiService._();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // ============================================================
  // PUBLIC
  // ============================================================

  Future<HomeKpiModel> getHomeKpi({
    required String userCode,
    required String storeCode,
    DateTime? businessDate,
  }) async {
    final db = await _databaseHelper.database;

    // ----------------------------------------------------------
    // BUSINESS DATE
    //
    // Normally uses real device date.
    // businessDate is available for testing.
    // ----------------------------------------------------------

    final now = businessDate ?? DateTime.now();

    final normalizedUser =
        userCode.trim().toUpperCase();

    final normalizedStore =
        storeCode.trim().toUpperCase();

    final monthYear =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    debugPrint('');
    debugPrint('========================================');
    debugPrint('HOME KPI ENGINE');
    debugPrint('========================================');
    debugPrint('User          : $normalizedUser');
    debugPrint('Store         : $normalizedStore');
    debugPrint('Month         : $monthYear');
    debugPrint(
      'Business Date : ${now.toIso8601String()}',
    );

    // ----------------------------------------------------------
    // 1. KPI TARGET
    // ----------------------------------------------------------

    final targetResult = await db.query(
      DBTables.kpiTarget,
      where: '''
        user_code = ?
        AND month_year = ?
      ''',
      whereArgs: [
        normalizedUser,
        monthYear,
      ],
      limit: 1,
    );

    final targetRow =
        targetResult.isNotEmpty
            ? targetResult.first
            : null;

    final targetSales =
        _toDouble(targetRow?['target_sales']);

    final targetBrandFocus =
        _toDouble(targetRow?['target_brand_focus']);

    // Keep imported Target working days.
    //
    // This value remains part of the KPI Target data.
    // It is NOT used to calculate dynamic remaining days.
    final workingDays =
        _toInt(targetRow?['working_days']);

    // ----------------------------------------------------------
    // 2. SALES MTD
    // ----------------------------------------------------------

    final mtdSales = await _getMtdSales(
      userCode: normalizedUser,
      storeCode: normalizedStore,
      now: now,
    );

    // ----------------------------------------------------------
    // 3. TODAY SALES
    // ----------------------------------------------------------

    final todaySales = await _getTodaySales(
      userCode: normalizedUser,
      storeCode: normalizedStore,
      now: now,
    );

    // ----------------------------------------------------------
    // 4. BRAND FOCUS SALES MTD
    // ----------------------------------------------------------

    final mtdBrandFocus =
        await _getMtdBrandFocusSales(
      userCode: normalizedUser,
      storeCode: normalizedStore,
      now: now,
    );

    // ----------------------------------------------------------
    // 5. TODAY BRAND FOCUS SALES
    // ----------------------------------------------------------

    final todayBrandFocus =
        await _getTodayBrandFocusSales(
      userCode: normalizedUser,
      storeCode: normalizedStore,
      now: now,
    );

    // ----------------------------------------------------------
    // 6. DANH MỤC CHƯA PHÁT SINH
    // Tồn đầu tháng -> theo dõi sell-out 30 ngày.
    // SKU phát sinh bán ít nhất 1 lần được trừ theo SKU unique.
    // ----------------------------------------------------------
    final assortment = await _getOpeningAssortment(
      userCode: normalizedUser,
      storeCode: normalizedStore,
      now: now,
    );

    // ----------------------------------------------------------
    // 6. ESTIMATED REMAINING WORKING DAYS
    //
    // IMPORTANT:
    //
    // Do NOT count sales transaction dates.
    //
    // SellTrack estimates working days from the calendar.
    //
    // The estimated working days calculation includes TODAY.
    // But "Remaining Days" used for daily target pacing must
    // exclude TODAY because today is already the current selling day.
    //
    // Example:
    //
    // August = 31 days
    // Today   = 11/08
    //
    // Calendar days remaining after today:
    // 31 - 11 = 20
    //
    // Estimated working days:
    // 20 x 6 / 7 = 17.14
    // ceil = 18
    //
    // Remaining selling days after today:
    // 18 - 1 = 17
    //
    // Therefore:
    //
    // Home -> "Còn 17 ngày làm việc"
    //
    // Whether PG has sales or not does NOT affect this number.
    // ----------------------------------------------------------

    final daysInMonth =
        DateTime(
          now.year,
          now.month + 1,
          0,
        ).day;

    final remainingCalendarDays =
        daysInMonth - now.day;

    final estimatedRemainingWorkingDays =
        (remainingCalendarDays * 6 / 7).ceil();

    final remainingWorkingDays =
        (estimatedRemainingWorkingDays - 1).clamp(0, 999);

    // Estimated calendar days elapsed.
    //
    // This is only an estimated pacing value.
    // It is NOT actual attendance.
    final estimatedWorkedDays =
        daysInMonth - remainingCalendarDays;

    // ----------------------------------------------------------
    // 7. TODAY REQUIRED SALES
    // ----------------------------------------------------------

    final remainingSales =
        _positive(
          targetSales - mtdSales,
        );

    final todayRequiredSales =
        _divideOrZero(
          remainingSales,
          remainingWorkingDays,
        );

    // ----------------------------------------------------------
    // 8. TODAY REQUIRED BRAND FOCUS
    // ----------------------------------------------------------

    final remainingBrandFocus =
        _positive(
          targetBrandFocus - mtdBrandFocus,
        );

    final todayRequiredBrandFocus =
        _divideOrZero(
          remainingBrandFocus,
          remainingWorkingDays,
        );

    // ----------------------------------------------------------
    // DEBUG
    // ----------------------------------------------------------

    debugPrint('');
    debugPrint('------------- RESULT ------------------');

    debugPrint(
      'Target Sales          : $targetSales',
    );

    debugPrint(
      'Sales MTD             : $mtdSales',
    );

    debugPrint(
      'Sales Today           : $todaySales',
    );

    debugPrint(
      'Target Focus          : $targetBrandFocus',
    );

    debugPrint(
      'Focus Sales MTD       : $mtdBrandFocus',
    );

    debugPrint(
      'Focus Sales Today     : $todayBrandFocus',
    );

    debugPrint(
      'Target Working Days   : $workingDays',
    );

    debugPrint(
      'Days In Month         : $daysInMonth',
    );

    debugPrint(
      'Calendar Days Left    : $remainingCalendarDays',
    );

    debugPrint(
      'Estimated Worked Days : $estimatedWorkedDays',
    );

    debugPrint(
      'Remaining Days        : $remainingWorkingDays',
    );

    debugPrint(
      'Need Sales Today      : $todayRequiredSales',
    );

    debugPrint(
      'Need Focus Today      : $todayRequiredBrandFocus',
    );

    debugPrint(
      '========================================',
    );

    // ----------------------------------------------------------
    // RETURN MODEL
    // ----------------------------------------------------------

    return HomeKpiModel(
      monthYear: monthYear,

      // Sales
      targetSales: targetSales,
      mtdSales: mtdSales,
      todaySales: todaySales,

      // Brand Focus
      targetBrandFocus: targetBrandFocus,
      mtdBrandFocus: mtdBrandFocus,
      todayBrandFocus: todayBrandFocus,

      // Working Days
      workingDays: workingDays,
      workedDays: estimatedWorkedDays,
      remainingWorkingDays: remainingWorkingDays,

      // Today's Required
      todayRequiredSales: todayRequiredSales,
      todayRequiredBrandFocus:
          todayRequiredBrandFocus,

      totalOpeningSku: assortment.totalSku,
      soldSku: assortment.soldSku,
      unsoldSku: assortment.unsoldSku.length,
      unsoldSkus: assortment.unsoldSku,
    );
  }

  // ============================================================
  // SALES MTD
  // ============================================================

  Future<double> _getMtdSales({
    required String userCode,
    required String storeCode,
    required DateTime now,
  }) async {
    final db =
        await _databaseHelper.database;

    final startOfMonth = DateTime(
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

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(amount), 0) AS total_sales
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 1
      ''',
      [
        startOfMonth.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        userCode,
        storeCode,
      ],
    );

    if (result.isEmpty) {
      return 0;
    }

    return _toDouble(
      result.first['total_sales'],
    );
  }

  // ============================================================
  // SALES TODAY
  // ============================================================

  Future<double> _getTodaySales({
    required String userCode,
    required String storeCode,
    required DateTime now,
  }) async {
    final db =
        await _databaseHelper.database;

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(amount), 0) AS total_sales
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 1
      ''',
      [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        userCode,
        storeCode,
      ],
    );

    if (result.isEmpty) {
      return 0;
    }

    return _toDouble(
      result.first['total_sales'],
    );
  }

  // ============================================================
  // BRAND FOCUS SALES MTD
  // ============================================================

  Future<double> _getMtdBrandFocusSales({
    required String userCode,
    required String storeCode,
    required DateTime now,
  }) async {
    final db =
        await _databaseHelper.database;

    final startOfMonth = DateTime(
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

    final focusColumn =
        _getFocusColumn(now.month);

    if (focusColumn == null) {
      debugPrint(
        'Brand Focus: No focus column '
        'for month ${now.month}',
      );

      return 0;
    }

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(s.amount), 0)
          AS total_focus_sales
      FROM ${DBTables.salesTransaction} s
      INNER JOIN ${DBTables.product} p
        ON p.barcode = s.barcode
      WHERE s.txn_datetime >= ?
        AND s.txn_datetime < ?
        AND UPPER(TRIM(s.user_code)) = ?
        AND UPPER(TRIM(s.store_code)) = ?
        AND s.report_status = 1
        AND p.$focusColumn = 1
      ''',
      [
        startOfMonth.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        userCode,
        storeCode,
      ],
    );

    if (result.isEmpty) {
      return 0;
    }

    return _toDouble(
      result.first['total_focus_sales'],
    );
  }

  // ============================================================
  // BRAND FOCUS SALES TODAY
  // ============================================================

  Future<double> _getTodayBrandFocusSales({
    required String userCode,
    required String storeCode,
    required DateTime now,
  }) async {
    final db =
        await _databaseHelper.database;

    final startOfToday = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow =
        startOfToday.add(
      const Duration(days: 1),
    );

    final focusColumn =
        _getFocusColumn(now.month);

    if (focusColumn == null) {
      debugPrint(
        'Brand Focus Today: No focus column '
        'for month ${now.month}',
      );

      return 0;
    }

    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(s.amount), 0)
          AS total_focus_sales
      FROM ${DBTables.salesTransaction} s
      INNER JOIN ${DBTables.product} p
        ON p.barcode = s.barcode
      WHERE s.txn_datetime >= ?
        AND s.txn_datetime < ?
        AND UPPER(TRIM(s.user_code)) = ?
        AND UPPER(TRIM(s.store_code)) = ?
        AND s.report_status = 1
        AND p.$focusColumn = 1
      ''',
      [
        startOfToday.toIso8601String(),
        startOfTomorrow.toIso8601String(),
        userCode,
        storeCode,
      ],
    );

    if (result.isEmpty) {
      return 0;
    }

    return _toDouble(
      result.first['total_focus_sales'],
    );
  }

  // ============================================================
  // OPENING ASSORTMENT / 30-DAY SELL-OUT
  // ============================================================

  Future<_OpeningAssortmentResult> _getOpeningAssortment({
    required String userCode,
    required String storeCode,
    required DateTime now,
  }) async {
    final db = await _databaseHelper.database;
    final monthStart = DateTime(now.year, now.month, 1);
    final nextMonth = DateTime(now.year, now.month + 1, 1);

    final periodRows = await db.query(
      DBTables.inventoryPeriod,
      where: '''
        store_code = ?
        AND user_code = ?
        AND period_start >= ?
        AND period_start < ?
      ''',
      whereArgs: [
        storeCode.trim().toUpperCase(),
        userCode.trim().toUpperCase(),
        monthStart.toIso8601String(),
        nextMonth.toIso8601String(),
      ],
      orderBy: 'period_start DESC',
    );

    if (periodRows.isEmpty) {
      return const _OpeningAssortmentResult.empty();
    }

    Map<String, dynamic>? selectedPeriod;
    for (final row in periodRows) {
      if ((row['status']?.toString().toUpperCase() ?? '') == 'OPEN') {
        selectedPeriod = row;
        break;
      }
    }
    selectedPeriod ??= periodRows.first;

    final periodId = selectedPeriod['period_id']?.toString() ?? '';
    if (periodId.isEmpty) {
      return const _OpeningAssortmentResult.empty();
    }

    final detailRows = await db.query(
      DBTables.inventoryPeriodDetail,
      where: 'period_id = ? AND opening_qty > 0',
      whereArgs: [periodId],
    );

    final opening = <String, UnsoldSkuModel>{};
    for (final row in detailRows) {
      final barcode = (row['barcode']?.toString() ?? '').trim();
      if (barcode.isEmpty) continue;
      opening.putIfAbsent(
        barcode,
        () => UnsoldSkuModel(
          barcode: barcode,
          skuCode: (row['sku_code']?.toString() ?? '').trim(),
          productName: (row['product_name']?.toString() ?? '').trim(),
          openingQty: _toInt(row['opening_qty']),
        ),
      );
    }

    if (opening.isEmpty) {
      return const _OpeningAssortmentResult.empty();
    }

    final endBy30Days = monthStart.add(const Duration(days: 30));
    final tomorrow = now.add(const Duration(days: 1));
    final salesEnd = tomorrow.isBefore(endBy30Days) ? tomorrow : endBy30Days;

    final soldRows = await db.rawQuery(
      '''
      SELECT DISTINCT barcode
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 1
        AND barcode IS NOT NULL
        AND TRIM(barcode) <> ''
      ''',
      [
        monthStart.toIso8601String(),
        salesEnd.toIso8601String(),
        userCode.trim().toUpperCase(),
        storeCode.trim().toUpperCase(),
      ],
    );

    final sold = <String>{};
    for (final row in soldRows) {
      final barcode = (row['barcode']?.toString() ?? '').trim();
      if (opening.containsKey(barcode)) sold.add(barcode);
    }

    final unsold = opening.entries
        .where((entry) => !sold.contains(entry.key))
        .map((entry) => entry.value)
        .toList();

    unsold.sort((a, b) {
      final byName = a.productName.toLowerCase().compareTo(
        b.productName.toLowerCase(),
      );
      if (byName != 0) return byName;
      return a.barcode.compareTo(b.barcode);
    });

    debugPrint(
      'OPENING ASSORTMENT 30-DAY: total=${opening.length}, '
      'sold=${sold.length}, unsold=${unsold.length}',
    );

    return _OpeningAssortmentResult(
      totalSku: opening.length,
      soldSku: sold.length,
      unsoldSku: unsold,
    );
  }

  // ============================================================
  // FOCUS COLUMN
  //
  // Product Master currently stores:
  //
  // focus_7
  // focus_8
  // focus_9
  //
  // ============================================================

  String? _getFocusColumn(int month) {
    switch (month) {
      case 7:
        return 'focus_7';

      case 8:
        return 'focus_8';

      case 9:
        return 'focus_9';

      default:
        return null;
    }
  }

  // ============================================================
  // HELPERS
  // ============================================================

  double _positive(double value) {
    if (value <= 0) {
      return 0;
    }

    return value;
  }

  double _divideOrZero(
    double value,
    int divisor,
  ) {
    if (divisor <= 0) {
      return 0;
    }

    return value / divisor;
  }

  double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
          value.toString(),
        ) ??
        0;
  }
}

class _OpeningAssortmentResult {
  final int totalSku;
  final int soldSku;
  final List<UnsoldSkuModel> unsoldSku;

  const _OpeningAssortmentResult({
    required this.totalSku,
    required this.soldSku,
    required this.unsoldSku,
  });

  const _OpeningAssortmentResult.empty()
      : totalSku = 0,
        soldSku = 0,
        unsoldSku = const [];
}
