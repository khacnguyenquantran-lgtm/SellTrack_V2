/// ------------------------------------------------------------
/// SellTrack V5
/// File: dashboard_service.dart
/// Module: Service
/// Purpose: CDS Dashboard Business Logic
/// Database Schema Version: 4
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/dashboard_model.dart';
import '../models/pg_summary_model.dart';
import '../models/store_health_model.dart';
import 'firestore_service.dart';
import 'store_health_service.dart';

class DashboardService {
  DashboardService._();

  static final DashboardService instance = DashboardService._();

  final FirestoreService _firestoreService =
      FirestoreService.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // ============================================================
  // PG SUMMARY
  // ============================================================

  Stream<List<PgSummaryModel>> watchPgSummary() {
    return _firestoreService.watchTransactions().map((snapshot) {
      try {
        final data = <String, double>{};

        for (final doc in snapshot.docs) {
          final row = doc.data();

          final code =
              row['user_code']?.toString().trim() ?? '';

          if (code.isEmpty) continue;

          // ----------------------------------------------------
          // Only submitted transactions
          // ----------------------------------------------------

          final reportStatus =
              _toInt(row['report_status']);

          if (reportStatus != 1) continue;

          data[code] =
              (data[code] ?? 0) +
              _toDouble(row['amount']);
        }

        final result = data.entries
            .map(
              (e) => PgSummaryModel(
                pgCode: e.key,
                sales: e.value,
                categoryFocus: 0,
                actualPercent: 0,
                variancePercent: 0,
              ),
            )
            .toList();

        result.sort(
          (a, b) => b.sales.compareTo(a.sales),
        );

        return result;
      } catch (e, s) {
        debugPrint(
          'watchPgSummary Error: $e',
        );

        debugPrintStack(
          stackTrace: s,
        );

        return <PgSummaryModel>[];
      }
    });
  }

  // ============================================================
  // WATCH TODAY DASHBOARD
  // ============================================================

  Stream<DashboardModel> watchTodayDashboard({
    required String cdsCode,
  }) {
    return _firestoreService
        .watchTransactions()
        .asyncMap((snapshot) async {
      try {
        final now = DateTime.now();

        // ------------------------------------------------------
        // Load active PGs
        // ------------------------------------------------------

        final users = await _firestore
            .collection('users')
            .where(
              'role',
              isEqualTo: 'PG',
            )
            .where(
              'active',
              isEqualTo: true,
            )
            .get();

        // ------------------------------------------------------
        // Load products
        // ------------------------------------------------------

        final products =
            await _firestoreService.getProducts();

        // ------------------------------------------------------
        // Current month targets
        // ------------------------------------------------------

        final monthKey = _monthKey(now);

        final targets = await _firestore
            .collection('kpi_targets')
            .where(
              'month_year',
              isEqualTo: monthKey,
            )
            .get();

        // ------------------------------------------------------
        // Quarter targets
        // ------------------------------------------------------

        final quarterMonths =
            _quarterMonths(now);

        final historyTargets =
            <String,
                List<QueryDocumentSnapshot<
                    Map<String, dynamic>>>>{};

        for (final month in quarterMonths) {
          final snap = await _firestore
              .collection('kpi_targets')
              .where(
                'month_year',
                isEqualTo: _monthKey(month),
              )
              .get();

          historyTargets[_monthKey(month)] =
              snap.docs;
        }

        // ------------------------------------------------------
        // Store Health
        // ------------------------------------------------------

        final storeHealth =
            await StoreHealthService.instance.loadForCds(
          cdsCode: cdsCode,
          now: now,
        );

        // ------------------------------------------------------
        // Build Dashboard
        // ------------------------------------------------------

        return _buildDashboard(
          transactionDocs: snapshot.docs,
          userDocs: users.docs,
          productDocs: products.docs,
          targetDocs: targets.docs,
          historyTargets: historyTargets,
          cdsCode: cdsCode,
          now: now,
          storeHealth: storeHealth,
        );
      } catch (e, s) {
        debugPrint(
          'watchTodayDashboard Error: $e',
        );

        debugPrintStack(
          stackTrace: s,
        );

        return DashboardModel.empty();
      }
    });
  }

  // ============================================================
  // BUILD DASHBOARD
  // ============================================================

  Future<DashboardModel> _buildDashboard({
    required List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>
        transactionDocs,
    required List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>
        userDocs,
    required List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>
        productDocs,
    required List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>
        targetDocs,
    required Map<
            String,
            List<
                QueryDocumentSnapshot<
                    Map<String, dynamic>>>>
        historyTargets,
    required String cdsCode,
    required DateTime now,
    required List<StoreHealthData> storeHealth,
  }) async {
    // ==========================================================
    // Brand Focus lookup
    // ==========================================================

    final focusByMonth =
        <int, Map<String, bool>>{};

    for (final month in _quarterMonths(now)) {
      focusByMonth[month.month] =
          _focusLookup(
        productDocs,
        _focusField(month.month),
      );
    }

    final currentFocus =
        focusByMonth[now.month] ??
            <String, bool>{};

    // ==========================================================
    // PG LIST
    // ==========================================================

    final pg = <String, _Pg>{};

    final cdsPgs = <String>{};

    for (final doc in userDocs) {
      final row = doc.data();

      final code =
          row['user_code']?.toString().trim() ?? '';

      if (code.isEmpty) continue;

      final rowCds =
          (row['cds_code'] ?? row['cds'])
              ?.toString()
              .trim() ??
          '';

      if (rowCds != cdsCode) continue;

      cdsPgs.add(code);

      pg[code] = _Pg(
        code: code,
        name:
            (row['full_name']
                        ?.toString()
                        .trim()
                        .isNotEmpty ??
                    false)
                ? row['full_name']
                    .toString()
                    .trim()
                : code,
        avatarUrl:
            row['avatar_url']
                    ?.toString()
                    .trim() ??
                '',
        avatarData:
            row['avatar_data']
                    ?.toString()
                    .trim() ??
                '',
      );
    }

    // ==========================================================
    // TARGETS
    // ==========================================================

    final targets =
        <String, _Target>{};

    double overallTarget = 0;

    double focusTarget = 0;

    int workingDays = 26;

    int passedDays = 0;

    for (final doc in targetDocs) {
      final row = doc.data();

      final code =
          row['user_code']?.toString().trim() ?? '';

      if (!cdsPgs.contains(code)) continue;

      final sales =
          _toDouble(
        row['target_sales'],
      );

      final focus =
          _toDouble(
        row['target_brand_focus'],
      );

      targets[code] =
          _Target(
        sales,
        focus,
      );

      overallTarget += sales;

      focusTarget += focus;

      final wd =
          _toInt(
        row['working_days'],
      );

      final pd =
          _toInt(
        row['passed_days'],
      );

      if (wd > 0) {
        workingDays = wd;
      }

      if (pd > passedDays) {
        passedDays = pd;
      }
    }

    // ==========================================================
    // DATE RANGE
    // ==========================================================

    final startMonth =
        DateTime(
      now.year,
      now.month,
      1,
    );

    final start45 =
        DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(
      const Duration(
        days: 44,
      ),
    );

    final startQuarter =
        _quarterMonths(now).first;

    // ==========================================================
    // DASHBOARD TOTALS
    // ==========================================================

    double todaySales = 0;

    double todayFocus = 0;

    double mtdSales = 0;

    double mtdFocus = 0;

    // ==========================================================
    // TRANSACTIONS
    // ==========================================================

    for (final doc in transactionDocs) {
      final row = doc.data();

      // --------------------------------------------------------
      // PG CODE
      // --------------------------------------------------------

      final code =
          row['user_code']?.toString().trim() ?? '';

      if (!cdsPgs.contains(code)) continue;

      // --------------------------------------------------------
      // IMPORTANT:
      // Only transactions that PG has submitted.
      //
      // report_status = 1
      // --------------------------------------------------------

      final reportStatus =
          _toInt(
        row['report_status'],
      );

      if (reportStatus != 1) {
        continue;
      }

      // --------------------------------------------------------
      // Transaction datetime
      // --------------------------------------------------------

      final date =
          _parseDate(
        row['txn_datetime'],
      );

      if (date == null) continue;

      // --------------------------------------------------------
      // Transaction values
      // --------------------------------------------------------

      final amount =
          _toDouble(
        row['amount'],
      );

      final qty =
          _toInt(
        row['qty'],
      );

      final sku =
          row['sku_code']
                  ?.toString()
                  .trim() ??
              '';

      final barcode =
          row['barcode']
                  ?.toString()
                  .trim() ??
              '';

      // ========================================================
      // MTD
      // ========================================================

      if (!date.isBefore(startMonth) &&
          !date.isAfter(now)) {
        final isFocus =
            currentFocus[barcode] == true;

        // ------------------------------------------------------
        // Overall MTD
        // ------------------------------------------------------

        mtdSales += amount;

        if (isFocus) {
          mtdFocus += amount;
        }

        // ------------------------------------------------------
        // PG MTD
        // ------------------------------------------------------

        pg[code]!.mtd += amount;

        if (isFocus) {
          pg[code]!.brandFocus += amount;
        }

        // ======================================================
        // TODAY
        // ======================================================

        if (_sameDate(
          date,
          now,
        )) {
          // ----------------------------------------------------
          // Today's total sales
          // ----------------------------------------------------

          todaySales += amount;

          // ----------------------------------------------------
          // PG Today's sales
          // ----------------------------------------------------

          pg[code]!.today += amount;

          // ----------------------------------------------------
          // Today's Offtake
          // ----------------------------------------------------

          pg[code]!.qty += qty;

          // ----------------------------------------------------
          // Today's SKU
          // ----------------------------------------------------

          if (sku.isNotEmpty) {
            pg[code]!.skus.add(sku);
          }

          // ----------------------------------------------------
          // Today's Brand Focus
          // ----------------------------------------------------

          if (isFocus) {
            todayFocus += amount;

            pg[code]!.todayFocus +=
                amount;
          }
        }
      }

      // ========================================================
      // UNSOLD 45 DAYS
      // ========================================================

      if (!date.isBefore(start45) &&
          !date.isAfter(now) &&
          barcode.isNotEmpty) {
        pg[code]!.sales45.add(
          barcode,
        );
      }

      // ========================================================
      // QUARTER HISTORY
      // ========================================================

      if (!date.isBefore(startQuarter) &&
          !date.isAfter(now)) {
        final monthKey =
            _monthKey(date);

        final bucket =
            pg[code]!.monthly.putIfAbsent(
          monthKey,
          () => _MonthBucket(),
        );

        bucket.sales += amount;

        final monthFocus =
            focusByMonth[date.month] ??
                <String, bool>{};

        if (monthFocus[barcode] ==
            true) {
          bucket.focus += amount;
        }
      }
    }

    // ==========================================================
    // OVERALL KPI
    // ==========================================================

    final double achievement =
        overallTarget > 0
            ? mtdSales /
                overallTarget *
                100
            : 0.0;

    final double focusAchievement =
        focusTarget > 0
            ? mtdFocus /
                focusTarget *
                100
            : 0.0;

    final double expected =
        workingDays > 0
            ? passedDays
                    .clamp(
                      0,
                      workingDays,
                    )
                    .toDouble() /
                workingDays *
                100
            : 0.0;

    // ==========================================================
    // EXECUTION
    // ==========================================================

    for (final code in cdsPgs) {
      final execution =
          await _loadExecution(
        pgCode: code,
        now: now,
        sold45: pg[code]!.sales45,
      );

      pg[code]!.unsold45 =
          execution.unsold45;

      pg[code]!.oos =
          execution.oos;

      pg[code]!.totalSku =
          execution.assortment;
    }

    // ==========================================================
    // PG PERFORMANCE
    // ==========================================================

    final performance =
        <PgPerformance>[];

    for (final code in cdsPgs) {
      final item = pg[code]!;

      final double target =
          targets[code]?.sales ??
              0.0;

      final double brandTarget =
          targets[code]?.focus ??
              0.0;

      final double pgAchievement =
          target > 0
              ? item.mtd /
                  target *
                  100
              : 0.0;

      final double pgBrandAchievement =
          brandTarget > 0
              ? item.brandFocus /
                  brandTarget *
                  100
              : 0.0;

      final history =
          <PgMonthlyPerformance>[];

      // --------------------------------------------------------
      // Quarter history
      // --------------------------------------------------------

      for (final month
          in _quarterMonths(now)) {
        final key =
            _monthKey(month);

        final monthTarget =
            _targetFor(
          historyTargets[key],
          code,
        );

        final monthSales =
            item.monthly[key]?.sales ??
                0;

        history.add(
          PgMonthlyPerformance(
            label: 'T${month.month}',
            achievement:
                monthTarget > 0
                    ? monthSales /
                        monthTarget *
                        100
                    : 0.0,
          ),
        );
      }

      performance.add(
        PgPerformance(
          pgCode: code,
          fullName: item.name,
          avatarUrl: item.avatarUrl,
          avatarData: item.avatarData,

          // ====================================================
          // TODAY DATA
          // ====================================================

          sales: item.today,
          qty: item.qty,
          sku: item.skus.length,
          totalSku: item.totalSku,

          // ====================================================
          // MTD DATA
          // ====================================================

          mtdSales: item.mtd,
          target: target,
          actual: item.mtd,
          gap: item.mtd - target,
          achievement: pgAchievement,

          // ====================================================
          // BRAND FOCUS
          // ====================================================

          brandFocusSales:
              item.brandFocus,

          brandFocusTarget:
              brandTarget,

          brandFocusAchievement:
              pgBrandAchievement,

          // ====================================================
          // EXECUTION
          // ====================================================

          unsold45Days:
              item.unsold45,

          oosSku:
              item.oos,

          // ====================================================
          // STATUS
          // ====================================================

          status:
              _status(
            pgAchievement,
          ),

          history: history,
        ),
      );
    }

    // ==========================================================
    // SORT PG
    // ==========================================================

    performance.sort(
      (a, b) =>
          b.mtdSales.compareTo(
        a.mtdSales,
      ),
    );

    // ==========================================================
    // RETURN DASHBOARD
    // ==========================================================

    return DashboardModel(
      // --------------------------------------------------------
      // TODAY
      // --------------------------------------------------------

      salesOverall:
          todaySales,

      focusSales:
          todayFocus,

      // --------------------------------------------------------
      // TARGET
      // --------------------------------------------------------

      targetOverall:
          overallTarget,

      // --------------------------------------------------------
      // KPI
      // --------------------------------------------------------

      achievement:
          achievement,

      timeProgress:
          achievement -
              expected,

      focusTarget:
          focusTarget,

      focusAchievement:
          focusAchievement,

      gap:
          mtdSales -
              overallTarget,

      // --------------------------------------------------------
      // Sync
      // --------------------------------------------------------

      pendingUpload: 0,

      executionStatus: '',

      // --------------------------------------------------------
      // PG Performance
      // --------------------------------------------------------

      pgPerformance:
          performance,

      // --------------------------------------------------------
      // Store Performance
      // --------------------------------------------------------

      storePerformance:
          const [],

      // --------------------------------------------------------
      // Store Health
      // --------------------------------------------------------

      storeHealth:
          storeHealth,
    );
  }

  // ============================================================
  // EXECUTION
  // ============================================================

  Future<_Execution> _loadExecution({
    required String pgCode,
    required DateTime now,
    required Set<String> sold45,
  }) async {
    final start =
        DateTime(
      now.year,
      now.month,
      1,
    );

    final periods =
        await _firestore
            .collection(
              'inventory_period',
            )
            .where(
              'user_code',
              isEqualTo: pgCode,
            )
            .get();

    final valid =
        periods.docs.where((d) {
      final date =
          _parseDate(
        d.data()['period_start'],
      );

      return date != null &&
          !date.isBefore(start);
    }).toList();

    if (valid.isEmpty) {
      return const _Execution.zero();
    }

    valid.sort(
      (a, b) {
        final da =
            _parseDate(
              a.data()['period_start'],
            ) ??
            DateTime(1900);

        final db =
            _parseDate(
              b.data()['period_start'],
            ) ??
            DateTime(1900);

        return db.compareTo(da);
      },
    );

    final period =
        valid.first;

    final periodId =
        period.data()['period_id']
                ?.toString() ??
            period.id;

    final details =
        await _firestore
            .collection(
              'inventory_period_detail',
            )
            .where(
              'period_id',
              isEqualTo: periodId,
            )
            .get();

    final assortment =
        <String>{};

    var oos = 0;

    for (final doc in details.docs) {
      final row = doc.data();

      final barcode =
          row['barcode']
                  ?.toString()
                  .trim() ??
              '';

      if (barcode.isEmpty) continue;

      assortment.add(
        barcode,
      );

      if (row['closing_qty'] !=
              null &&
          _toInt(
                row['closing_qty'],
              ) <=
              1) {
        oos++;
      }
    }

    return _Execution(
      assortment:
          assortment.length,
      unsold45:
          assortment
              .difference(
                sold45,
              )
              .length,
      oos: oos,
    );
  }

  // ============================================================
  // BRAND FOCUS LOOKUP
  // ============================================================

  Map<String, bool> _focusLookup(
    List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>
        docs,
    String? field,
  ) {
    final result =
        <String, bool>{};

    if (field == null) {
      return result;
    }

    for (final doc in docs) {
      final row = doc.data();

      final barcode =
          row['barcode']
                  ?.toString()
                  .trim() ??
              '';

      if (barcode.isNotEmpty) {
        result[barcode] =
            _toInt(
                  row[field],
                ) ==
                1;
      }
    }

    return result;
  }

  // ============================================================
  // FOCUS FIELD
  // ============================================================

  String? _focusField(
    int month,
  ) =>
      'focus_$month';

  // ============================================================
  // QUARTER
  // ============================================================

  List<DateTime> _quarterMonths(
    DateTime now,
  ) {
    final start =
        ((now.month - 1) ~/ 3) *
                3 +
            1;

    return List.generate(
      3,
      (i) => DateTime(
        now.year,
        start + i,
        1,
      ),
    );
  }

  // ============================================================
  // MONTH KEY
  // ============================================================

  String _monthKey(
    DateTime d,
  ) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}';

  // ============================================================
  // TARGET
  // ============================================================

  double _targetFor(
    List<
            QueryDocumentSnapshot<
                Map<String, dynamic>>>?
        docs,
    String code,
  ) {
    if (docs == null) {
      return 0;
    }

    for (final doc in docs) {
      if (doc.data()['user_code']
              ?.toString()
              .trim() ==
          code) {
        return _toDouble(
          doc.data()['target_sales'],
        );
      }
    }

    return 0;
  }

  // ============================================================
  // STATUS
  // ============================================================

  String _status(
    double achievement,
  ) =>
      achievement >= 100
          ? 'TỐT'
          : achievement >= 80
              ? 'TRUNG BÌNH'
              : 'CHẬM';

  // ============================================================
  // SAME DATE
  // ============================================================

  bool _sameDate(
    DateTime a,
    DateTime b,
  ) =>
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  // ============================================================
  // PARSE DATE
  // ============================================================

  DateTime? _parseDate(
    dynamic value,
  ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    return DateTime.tryParse(
      value?.toString() ?? '',
    );
  }

  // ============================================================
  // SAFE INT
  // ============================================================

  int _toInt(
    dynamic value,
  ) {
    return value is num
        ? value.toInt()
        : int.tryParse(
              value?.toString() ?? '',
            ) ??
            0;
  }

  // ============================================================
  // SAFE DOUBLE
  // ============================================================

  double _toDouble(
    dynamic value,
  ) {
    return value is num
        ? value.toDouble()
        : double.tryParse(
              value?.toString() ?? '',
            ) ??
            0;
  }
}

// ============================================================
// TARGET MODEL
// ============================================================

class _Target {
  final double sales;
  final double focus;

  const _Target(
    this.sales,
    this.focus,
  );
}

// ============================================================
// MONTH BUCKET
// ============================================================

class _MonthBucket {
  double sales = 0;
  double focus = 0;
}

// ============================================================
// PG INTERNAL MODEL
// ============================================================

class _Pg {
  final String code;
  final String name;
  final String avatarUrl;
  final String avatarData;

  // ------------------------------------------------------------
  // TODAY
  // ------------------------------------------------------------

  double today = 0;
  double todayFocus = 0;
  int qty = 0;
  final Set<String> skus = {};

  // ------------------------------------------------------------
  // MTD
  // ------------------------------------------------------------

  double mtd = 0;
  double brandFocus = 0;

  // ------------------------------------------------------------
  // EXECUTION
  // ------------------------------------------------------------

  int totalSku = 0;
  int unsold45 = 0;
  int oos = 0;

  // ------------------------------------------------------------
  // 45 DAYS
  // ------------------------------------------------------------

  final Set<String> sales45 = {};

  // ------------------------------------------------------------
  // QUARTER
  // ------------------------------------------------------------

  final Map<String, _MonthBucket> monthly = {};

  _Pg({
    required this.code,
    required this.name,
    this.avatarUrl = '',
    this.avatarData = '',
  });
}

// ============================================================
// EXECUTION RESULT
// ============================================================

class _Execution {
  final int assortment;
  final int unsold45;
  final int oos;

  const _Execution({
    required this.assortment,
    required this.unsold45,
    required this.oos,
  });

  const _Execution.zero()
      : assortment = 0,
        unsold45 = 0,
        oos = 0;
}